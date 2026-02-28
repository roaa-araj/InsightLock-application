import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:installed_apps/app_category.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';

import '../models/blocking_models.dart';
import '../../../models/user_models.dart';
import '../../../models/usage_models.dart';
import '../../../services/ai_behavior_service.dart';
import '../../../services/app_blocking_service.dart';
import '../../usage_monitoring/services/usage_tracking_service.dart';
import '../../authentication/services/authentication_service.dart';

class BlockingRulesService extends GetxService {
  // Dependencies
  late final AIBehaviorService _aiService;
  late final UsageTrackingService _usageService;
  late final AuthenticationService _authService;
  late final AppBlockingService _appBlockingService;

  // Storage boxes
  Box<BlockingRule>? _rulesBox;
  Box<ManualBlock>? _manualBlocksBox;
  Box<AppBlockEvent>? _blockEventsBox;
  Box<UsageSession>? _usageSessionsBox;

  // Reactive state
  final RxList<BlockingRule> _rules = <BlockingRule>[].obs;
  final RxList<ManualBlock> _manualBlocks = <ManualBlock>[].obs;
  final RxList<AppBlockEvent> _blockEvents = <AppBlockEvent>[].obs;
  final RxBool _blockingEnabled = true.obs;
  final RxMap<String, BlockReason> _currentlyBlockedApps =
      <String, BlockReason>{}.obs;

  // Usage tracking for rules
  final Map<String, Duration> _dailyAppUsage = {};
  final Map<String, DateTime> _lastUsageCheck = {};
  Timer? _monitoringTimer;

  // Getters
  List<BlockingRule> get rules => _rules;

  List<ManualBlock> get manualBlocks => _manualBlocks;

  List<AppBlockEvent> get blockEvents => _blockEvents;

  bool get blockingEnabled => _blockingEnabled.value;

  Map<String, BlockReason> get currentlyBlockedApps =>
      Map.from(_currentlyBlockedApps);

  @override
  void onInit() {
    super.onInit();
    debugPrint('🔒 BlockingRulesService → Initializing');
    _initializeDependencies();
    _initializeStorage();
    _startMonitoring();
  }

  @override
  void onClose() {
    _monitoringTimer?.cancel();
    _rulesBox?.close();
    _manualBlocksBox?.close();
    _blockEventsBox?.close();
    _usageSessionsBox?.close();
    super.onClose();
  }

  void _initializeDependencies() {
    try {
      _aiService = Get.put(AIBehaviorService());//<AIBehaviorService>();
      _usageService = Get.put(UsageTrackingService());
      _authService = Get.put(AuthenticationService());
      _appBlockingService = Get.put(AppBlockingService());

      // _aiService = Get.find<AIBehaviorService>();
      // _usageService = Get.find<UsageTrackingService>();
      // _authService = Get.find<AuthenticationService>();
      // _appBlockingService = Get.find<AppBlockingService>();
      debugPrint('🔒 Dependencies initialized successfully');
    } catch (e) {
      debugPrint('🔒 ⚠️ Warning: Some dependencies not found: $e');
      // Continue initialization - services might not be required for all features
    }
  }

  Future<void> _initializeStorage() async {
    debugPrint('🔒 Initializing storage boxes');
    try {
      _rulesBox = await Hive.openBox<BlockingRule>('blocking_rules');
      _manualBlocksBox = await Hive.openBox<ManualBlock>('manual_blocks');
      _blockEventsBox = await Hive.openBox<AppBlockEvent>('block_events');
      _usageSessionsBox = await Hive.openBox<UsageSession>('usage_sessions');

      _loadDataFromStorage();
      debugPrint('🔒 Storage initialization completed');
    } catch (e) {
      debugPrint('🔒 ❌ Storage initialization failed: $e');
    }
  }

  void _loadDataFromStorage() {
    _rules.clear();
    _manualBlocks.clear();
    _blockEvents.clear();

    // Load rules
    _rulesBox?.values.forEach((rule) {
      _rules.add(rule);
    });

    // Load manual blocks - only active ones
    _manualBlocksBox?.values.forEach((block) {
      if (block.isActive) {
        _manualBlocks.add(block);
      }
    });

    // Load recent block events (last 30 days)
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    _blockEventsBox?.values.forEach((event) {
      if (event.blockedAt.isAfter(thirtyDaysAgo)) {
        _blockEvents.add(event);
      }
    });

    debugPrint(
      '🔒 Loaded ${_rules.length} rules, ${_manualBlocks.length} manual blocks',
    );
    _loadDefaultRulesIfEmpty();
  }

  void _loadDefaultRulesIfEmpty() {
    if (_rules.isEmpty) {
      debugPrint('🔒 Loading default rules');
      final currentUser = _getCurrentUser();

      if (currentUser != null) {
        // Example default rule for demonstration
        final defaultRule = BlockingRule.createCategoryRule(
          name: 'Limit Social Media',
          targetCategory: AppCategory.social.name,
          usageDurationLimit: const Duration(hours: 2),
          daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
          createdByUserId: currentUser.id,
        );
        _addRuleInternal(defaultRule);
      }
    }
  }

  void _startMonitoring() {
    debugPrint('🔒 Starting monitoring timer');
    _monitoringTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkBlockingRules();
      _processAIDetection();
    });

    // Initial check
    Future.delayed(const Duration(seconds: 5), () {
      _checkBlockingRules();
    });
  }

  // ===================== USER PERMISSION METHODS =====================

  AppUser? _getCurrentUser() {
    try {
      return _authService.currentUser.value;
    } catch (e) {
      debugPrint('🔒 ⚠️ Cannot get current user: $e');
      return null;
    }
  }

  bool _canModifyBlocking([AppUser? user]) {
    final currentUser = user ?? _getCurrentUser();
    if (currentUser == null) return false;

    // Only Parent and Normal users can modify blocking
    // return currentUser.userType == UserType.parent ||
    //     currentUser.userType == UserType.normal;
    return true;
  }

  bool _canUnblockApp([AppUser? user]) {
    return _canModifyBlocking(user);
  }

  // ===================== MANUAL BLOCKING METHODS =====================

  Future<bool> manuallyBlockApp(String packageName, [String? reason]) async {
    final user = _getCurrentUser();
    if (!_canModifyBlocking(user)) {
      debugPrint('🔒 ❌ User ${user?.userType} cannot block apps');
      return false;
    }

    // Check if already manually blocked
    final existingBlock = _manualBlocks.firstWhereOrNull(
      (block) => block.packageName == packageName && block.isActive,
    );

    if (existingBlock != null) {
      debugPrint('🔒 ⚠️ App $packageName already manually blocked');
      return false;
    }

    final manualBlock = ManualBlock.create(
      packageName: packageName,
      blockedByUserId: user!.id,
      reason: reason,
    );

    // Save to storage
    await _manualBlocksBox?.put(manualBlock.id, manualBlock);
    _manualBlocks.add(manualBlock);

    // Update currently blocked apps
    _currentlyBlockedApps[packageName] = BlockReason.manual;

    // Actually block the app using AppBlockingService
    try {
      await _appBlockingService.blockSpecificApp(packageName);
    } catch (e) {
      debugPrint('🔒 ⚠️ Failed to execute actual app blocking for $packageName: $e');
    }

    // Log the event
    await _logBlockEvent(
      packageName: packageName,
      blockReason: BlockReason.manual,
      priority: BlockingPriority.manual,
    );

    debugPrint('🔒 ✅ Manually blocked app: $packageName');
    return true;
  }

  Future<bool> manuallyUnblockApp(String packageName) async {
    final user = _getCurrentUser();
    if (!_canUnblockApp(user)) {
      debugPrint('🔒 ❌ User ${user?.userType} cannot unblock apps');
      return false;
    }

    final blockIndex = _manualBlocks.indexWhere(
      (block) => block.packageName == packageName && block.isActive,
    );

    if (blockIndex == -1) {
      debugPrint('🔒 ⚠️ No active manual block found for $packageName');
      return false;
    }

    final originalBlock = _manualBlocks[blockIndex];
    final unblockedBlock = originalBlock.unblock(user!.id);

    // Update storage
    await _manualBlocksBox?.put(unblockedBlock.id, unblockedBlock);
    _manualBlocks[blockIndex] = unblockedBlock;

    // Remove from current blocks only if it's not blocked by other rules
    if (!_isBlockedByOtherRules(packageName)) {
      _currentlyBlockedApps.remove(packageName);
      
      // Actually unblock the app using AppBlockingService
      try {
        await _appBlockingService.unblockSpecificApp(packageName);
      } catch (e) {
        debugPrint('🔒 ⚠️ Failed to execute actual app unblocking for $packageName: $e');
      }
    }

    debugPrint('🔒 ✅ Manually unblocked app: $packageName');
    return true;
  }

  // ===================== RULE MANAGEMENT METHODS =====================

  Future<bool> addRule(BlockingRule rule) async {
    if (!_canModifyBlocking()) {
      debugPrint('🔒 ❌ User cannot add rules');
      return false;
    }

    return _addRuleInternal(rule);
  }

  Future<bool> _addRuleInternal(BlockingRule rule) async {
    await _rulesBox?.put(rule.id, rule);
    _rules.add(rule);
    debugPrint('🔒 ✅ Added rule: ${rule.name}');
    _checkBlockingRules(); // Immediate check
    return true;
  }

  Future<bool> updateRule(String ruleId, BlockingRule updatedRule) async {
    if (!_canModifyBlocking()) {
      debugPrint('🔒 ❌ User cannot update rules');
      return false;
    }

    final index = _rules.indexWhere((rule) => rule.id == ruleId);
    if (index == -1) {
      debugPrint('🔒 ❌ Rule not found: $ruleId');
      return false;
    }

    await _rulesBox?.put(updatedRule.id, updatedRule);
    _rules[index] = updatedRule;
    debugPrint('🔒 ✅ Updated rule: ${updatedRule.name}');
    _checkBlockingRules(); // Immediate check
    return true;
  }

  Future<bool> removeRule(String ruleId) async {
    if (!_canModifyBlocking()) {
      debugPrint('🔒 ❌ User cannot remove rules');
      return false;
    }

    final rule = _rules.firstWhereOrNull((r) => r.id == ruleId);
    if (rule == null) {
      debugPrint('🔒 ❌ Rule not found: $ruleId');
      return false;
    }

    // Don't allow removing AI-generated rules unless parent
    final user = _getCurrentUser();
    // if (rule.isAiGenerated ) {
    //   debugPrint('🔒 ❌ Only parents can remove AI-generated rules');
    //   return false;
    // }

    await _rulesBox?.delete(ruleId);
    _rules.removeWhere((rule) => rule.id == ruleId);
    debugPrint('🔒 ✅ Removed rule: ${rule.name}');
    _checkBlockingRules(); // Immediate check
    return true;
  }

  Future<bool> toggleRule(String ruleId) async {
    if (!_canModifyBlocking()) {
      debugPrint('🔒 ❌ User cannot toggle rules');
      return false;
    }

    final index = _rules.indexWhere((rule) => rule.id == ruleId);
    if (index == -1) {
      debugPrint('🔒 ❌ Rule not found: $ruleId');
      return false;
    }

    final rule = _rules[index];
    final toggledRule = rule.copyWith(isEnabled: !rule.isEnabled);

    await _rulesBox?.put(toggledRule.id, toggledRule);
    _rules[index] = toggledRule;

    debugPrint(
      '🔒 ✅ Toggled rule: ${rule.name} (enabled: ${toggledRule.isEnabled})',
    );
    _checkBlockingRules(); // Immediate check
    return true;
  }

  // ===================== BLOCKING LOGIC METHODS =====================

  // void _checkBlockingRules() async {
  //   if (!_blockingEnabled.value) return;
  //
  //   debugPrint('🔒 🔍 Checking blocking rules');
  //   final currentlyBlocked = <String, BlockReason>{};
  //
  //   // Check manual blocks first (highest priority after AI)
  //   for (final manualBlock in _manualBlocks) {
  //     if (manualBlock.isActive) {
  //       currentlyBlocked[manualBlock.packageName] = BlockReason.manual;
  //     }
  //   }
  //
  //   // Check time-based and usage-based rules
  //   await _checkUsageBasedRules(currentlyBlocked);
  //   await _checkTimeBasedRules(currentlyBlocked);
  //
  //   // Update the current blocked apps
  //   _currentlyBlockedApps.value = currentlyBlocked;
  //
  //   // Synchronize with AppBlockingService
  //   try {
  //     await _appBlockingService.refreshBlockedApps();
  //   } catch (e) {
  //     debugPrint('🔒 ⚠️ Failed to synchronize with AppBlockingService: $e');
  //   }
  //
  //   debugPrint('🔒 Currently blocked apps: ${currentlyBlocked.keys.toList()}');
  // }
  void _checkBlockingRules() async {
    if (!_blockingEnabled.value) return;

    debugPrint('🔒 🔍 Checking blocking rules');
    final currentlyBlocked = <String, BlockReason>{};

    // Manual blocks
    for (final manualBlock in _manualBlocks) {
      if (manualBlock.isActive) {
        currentlyBlocked[manualBlock.packageName] = BlockReason.manual;
      }
    }

    // Time-based & usage-based rules
    await _checkUsageBasedRules(currentlyBlocked);
    await _checkTimeBasedRules(currentlyBlocked);

    // Update AppBlockingService
    List<String> blockedNatively = [];
    try {
      blockedNatively = await _appBlockingService.refreshBlockedApps();
    } catch (e) {
      debugPrint('🔒 ⚠️ Failed to refresh native blocked apps: $e');
    }

    // Merge native blocks into currentlyBlocked
    for (final packageName in blockedNatively) {
      if (!currentlyBlocked.containsKey(packageName)) {
        currentlyBlocked[packageName] = BlockReason.manual; // fallback reason
      }
    }

    _currentlyBlockedApps.value = currentlyBlocked;

    debugPrint('🔒 Currently blocked apps: ${_currentlyBlockedApps.keys.toList()}');
  }


  Future<void> _checkTimeBasedRules(
    Map<String, BlockReason> currentlyBlocked,
  ) async {
    for (final rule in _rules) {
      if (!rule.isEnabled || !rule.isActiveNow()) continue;

      if (rule.timeStart != null && rule.timeEnd != null) {
        if (rule.targetType == RuleTargetType.specificApp &&
            rule.packageName != null) {
          // Only block if not already blocked by higher priority
          if (!currentlyBlocked.containsKey(rule.packageName)) {
            currentlyBlocked[rule.packageName!] = BlockReason.timeRestriction;
            await _logBlockEvent(
              packageName: rule.packageName!,
              ruleId: rule.id,
              blockReason: BlockReason.timeRestriction,
              priority: rule.priority,
            );
          }
        } else if (rule.targetType == RuleTargetType.category &&
            rule.targetCategory != null) {
          final appsInCategory = await _getAppsInCategory(rule.targetCategory!);
          for (final app in appsInCategory) {
            if (!currentlyBlocked.containsKey(app.packageName)) {
              currentlyBlocked[app.packageName] = BlockReason.timeRestriction;
              await _logBlockEvent(
                packageName: app.packageName,
                ruleId: rule.id,
                blockReason: BlockReason.timeRestriction,
                priority: rule.priority,
              );
            }
          }
        }
      }
    }
  }

  Future<void> _checkUsageBasedRules(
    Map<String, BlockReason> currentlyBlocked,
  ) async {
    // Update daily usage statistics
    await _updateDailyUsageStats();

    for (final rule in _rules) {
      if (!rule.isEnabled || rule.usageDurationLimit == null) continue;

      if (rule.targetType == RuleTargetType.specificApp &&
          rule.packageName != null) {
        final usage = _dailyAppUsage[rule.packageName] ?? Duration.zero;
        if (usage >= rule.usageDurationLimit!) {
          if (!currentlyBlocked.containsKey(rule.packageName)) {
            currentlyBlocked[rule.packageName!] = BlockReason.usageLimit;
            await _logBlockEvent(
              packageName: rule.packageName!,
              ruleId: rule.id,
              blockReason: BlockReason.usageLimit,
              priority: rule.priority,
            );
          }
        }
      } else if (rule.targetType == RuleTargetType.category &&
          rule.targetCategory != null) {
        final appsInCategory = await _getAppsInCategory(rule.targetCategory!);
        Duration totalCategoryUsage = Duration.zero;

        for (final app in appsInCategory) {
          totalCategoryUsage +=
              _dailyAppUsage[app.packageName] ?? Duration.zero;
        }

        if (totalCategoryUsage >= rule.usageDurationLimit!) {
          for (final app in appsInCategory) {
            if (!currentlyBlocked.containsKey(app.packageName)) {
              currentlyBlocked[app.packageName] = BlockReason.usageLimit;
              await _logBlockEvent(
                packageName: app.packageName,
                ruleId: rule.id,
                blockReason: BlockReason.usageLimit,
                priority: rule.priority,
              );
            }
          }
        }
      }
    }
  }

  Future<void> _updateDailyUsageStats() async {
    try {
      final appUsageList = _usageService.appUsageList;
      final today = DateTime.now().copyWith(
        hour: 0,
        minute: 0,
        second: 0,
        microsecond: 0,
      );

      for (final appUsage in appUsageList) {
        if (appUsage.packageName != null &&
            appUsage.totalTimeInForeground != null) {
          // Convert milliseconds to Duration
          _dailyAppUsage[appUsage.packageName!] = Duration(
            milliseconds: appUsage.totalTimeInForeground!,
          );
        }
      }

      _lastUsageCheck['lastUpdate'] = DateTime.now();
    } catch (e) {
      debugPrint('🔒 ⚠️ Error updating usage stats: $e');
    }
  }

  /// Apply AI-generated blocks for high-risk users (Public method)
  Future<void> applyAIGeneratedBlocks() async {
    try {
      await _handleAIAddictionDetection();
      debugPrint('🔒 🤖 AI-generated blocks applied successfully');
    } catch (e) {
      debugPrint('🔒 🤖 ❌ Error applying AI-generated blocks: $e');
      rethrow;
    }
  }

  // ===================== AI INTEGRATION METHODS =====================

  void _processAIDetection() async {
    try {
      if (_aiService.addictionRiskScore.value > 0.8) {
        // High addiction risk
        debugPrint(
          '🔒 🤖 High addiction risk detected (${_aiService.addictionRiskScore.value})',
        );
        await _handleAIAddictionDetection();
      }
    } catch (e) {
      debugPrint('🔒 ⚠️ Error processing AI detection: $e');
    }
  }

  Future<void> _handleAIAddictionDetection() async {
    final user = _getCurrentUser();
    if (user == null) return;

    // Get top 2 most used apps
    final topApps = await _getTopUsedApps(2);

    for (final appInfo in topApps) {
      // Check if app is in Games or Social Media category
      if (_isProblematicCategory(appInfo.category)) {
        await _createAIGeneratedBlock(appInfo, user.id);
      }
    }
  }

  Future<List<AppUsageInfo>> _getTopUsedApps(int count) async {
    final appUsageList = List<AppUsageInfo>.from(_usageService.appUsageList);
    appUsageList.sort(
      (a, b) => (b.totalTimeInForeground ?? 0).compareTo(
        a.totalTimeInForeground ?? 0,
      ),
    );

    return appUsageList.take(count).toList();
  }

  bool _isProblematicCategory(AppCategory? category) {
    return category == AppCategory.game || category == AppCategory.social;
  }

  Future<void> _createAIGeneratedBlock(
    AppUsageInfo appInfo,
    String userId,
  ) async {
    // Check if already blocked by AI
    final existingAIRule = _rules.firstWhereOrNull(
      (rule) => rule.isAiGenerated && rule.packageName == appInfo.packageName,
    );

    if (existingAIRule != null) {
      debugPrint('🔒 🤖 AI rule already exists for ${appInfo.packageName}');
      return;
    }

    final aiRule = BlockingRule.createAiGeneratedRule(
      name: 'AI Protection: ${appInfo.appName ?? appInfo.packageName}',
      packageName: appInfo.packageName!,
      createdByUserId: userId,
    );

    await _addRuleInternal(aiRule);

    // Immediately block the app
    _currentlyBlockedApps[appInfo.packageName!] =
        BlockReason.aiAddictionProtection;

    // Actually block the app using AppBlockingService
    try {
      await _appBlockingService.blockSpecificApp(appInfo.packageName!);
    } catch (e) {
      debugPrint('🔒 🤖 ⚠️ Failed to execute actual app blocking for AI rule ${appInfo.packageName}: $e');
    }

    await _logBlockEvent(
      packageName: appInfo.packageName!,
      ruleId: aiRule.id,
      blockReason: BlockReason.aiAddictionProtection,
      priority: BlockingPriority.aiAddiction,
    );

    debugPrint('🔒 🤖 AI automatically blocked: ${appInfo.appName}');
  }

  // ===================== UTILITY METHODS =====================

  bool isAppBlocked(String packageName) {
    return _currentlyBlockedApps.containsKey(packageName);
  }

  BlockReason? getBlockReason(String packageName) {
    return _currentlyBlockedApps[packageName];
  }

  String getBlockMessage(String packageName) {
    final reason = getBlockReason(packageName);
    if (reason == null) return '';

    // Try to get app name
    String appName = packageName;
    try {
      final appInfo = _usageService.appUsageList.firstWhereOrNull(
        (app) => app.packageName == packageName,
      );
      appName = appInfo?.appName ?? packageName;
    } catch (e) {
      // Use package name if app name not found
    }

    switch (reason) {
      case BlockReason.manual:
        return '$appName has been manually blocked by a parent or admin.';
      case BlockReason.timeRestriction:
        return '$appName is blocked during this time period according to your schedule.';
      case BlockReason.usageLimit:
        return 'You\'ve reached your daily usage limit for $appName.';
      case BlockReason.aiAddictionProtection:
        return '$appName has been automatically blocked due to excessive usage patterns. This helps protect your digital wellbeing.';
    }
  }

  bool _isBlockedByOtherRules(String packageName) {
    // Check if app would be blocked by any active rule other than manual block
    for (final rule in _rules) {
      if (rule.isEnabled &&
          rule.appliesToPackage(packageName) &&
          rule.isActiveNow()) {
        return true;
      }
    }
    return false;
  }

  Future<List<AppInfo>> _getAppsInCategory(String category) async {
    try {
      final allApps = await InstalledApps.getInstalledApps(
        excludeSystemApps: true,
        excludeNonLaunchableApps: true,
      );
      return allApps.where((app) => app.category.name == category).toList();
    } catch (e) {
      debugPrint('🔒 ⚠️ Error getting apps in category: $e');
      return [];
    }
  }

  Future<void> _logBlockEvent({
    required String packageName,
    String? ruleId,
    required BlockReason blockReason,
    required BlockingPriority priority,
  }) async {
    final event = AppBlockEvent.create(
      packageName: packageName,
      ruleId: ruleId,
      blockReason: blockReason,
      priority: priority,
    );

    await _blockEventsBox?.put(event.id, event);
    _blockEvents.add(event);
  }

  // ===================== QUERY METHODS =====================

  List<BlockingRule> getRulesForUser(String userId) {
    return _rules.where((rule) => rule.createdByUserId == userId).toList();
  }

  List<BlockingRule> getActiveRulesForApp(String packageName) {
    return _rules
        .where(
          (rule) =>
              rule.isEnabled &&
              rule.appliesToPackage(packageName) &&
              rule.isActiveNow(),
        )
        .toList();
  }

  List<AppBlockEvent> getRecentBlockEvents([int days = 7]) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return _blockEvents
        .where((event) => event.blockedAt.isAfter(cutoffDate))
        .toList();
  }

  List<String> getCurrentlyBlockedAppsList() {
    return _currentlyBlockedApps.keys.toList();
  }

  // ===================== ADMIN METHODS =====================

  Future<void> enableBlocking() async {
    _blockingEnabled.value = true;
    
    // Enable App Blocking Service
    try {
      final success = await _appBlockingService.enableBlocking();
      if (!success) {
        debugPrint('🔒 ⚠️ Failed to enable AppBlockingService - check permissions');
      }
    } catch (e) {
      debugPrint('🔒 ⚠️ Error enabling AppBlockingService: $e');
    }
    
    _checkBlockingRules();
    debugPrint('🔒 ✅ Blocking enabled');
  }

  Future<void> disableBlocking() async {
    if (!_canModifyBlocking()) {
      debugPrint('🔒 ❌ User cannot disable blocking');
      return;
    }

    _blockingEnabled.value = false;
    _currentlyBlockedApps.clear();
    
    // Disable App Blocking Service
    try {
      await _appBlockingService.disableBlocking();
    } catch (e) {
      debugPrint('🔒 ⚠️ Error disabling AppBlockingService: $e');
    }
    
    debugPrint('🔒 🔓 Blocking disabled');
  }

  // ===================== PERMISSION METHODS =====================

  /// Check if we have required permissions for app blocking
  Future<bool> hasBlockingPermissions() async {
    try {
      return await _appBlockingService.hasBlockingPermissions();
    } catch (e) {
      debugPrint('🔒 ❌ Error checking blocking permissions: $e');
      return false;
    }
  }

  /// Request permissions for app blocking
  Future<bool> requestBlockingPermissions() async {
    try {
      return await _appBlockingService.requestBlockingPermissions();
    } catch (e) {
      debugPrint('🔒 ❌ Error requesting blocking permissions: $e');
      return false;
    }
  }

  /// Get status information from AppBlockingService
  Map<String, dynamic> getAppBlockingStatus() {
    try {
      return _appBlockingService.getStatus();
    } catch (e) {
      debugPrint('🔒 ❌ Error getting app blocking status: $e');
      return {
        'isBlockingActive': false,
        'activelyBlockedApps': <String>[],
        'hasSubscription': false,
        'error': e.toString(),
      };
    }
  }

  Future<void> clearAllRules() async {
    if (!_canModifyBlocking()) return;

    final user = _getCurrentUser();
    // if (user?.userType != UserType.parent) {
    //   debugPrint('🔒 ❌ Only parents can clear all rules');
    //   return;
    // }

    await _rulesBox?.clear();
    _rules.clear();
    _currentlyBlockedApps.clear();
    debugPrint('🔒 🗑️ Cleared all rules');
  }
}
