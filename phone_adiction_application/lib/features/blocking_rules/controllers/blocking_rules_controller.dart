import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:installed_apps/app_category.dart';
import 'package:phone_adiction_application/features/authentication/services/auth_service.dart';

import '../models/blocking_models.dart';
import '../services/blocking_rules_service.dart';
import '../../../models/user_models.dart';

class BlockingRulesController extends GetxController {
  final BlockingRulesService _blockingService =
      Get.find<BlockingRulesService>();

  // Reactive getters that bind to the service
  RxList<BlockingRule> get rules => _blockingService.rules.obs;

  RxList<ManualBlock> get manualBlocks => _blockingService.manualBlocks.obs;

  RxList<AppBlockEvent> get blockEvents => _blockingService.blockEvents.obs;

  RxBool get blockingEnabled => _blockingService.blockingEnabled.obs;

  RxMap<String, BlockReason> get currentlyBlockedApps =>
      _blockingService.currentlyBlockedApps.obs;

  final AuthService authService = Get.find<AuthService>();

  // UI state
  final RxInt _selectedTabIndex = 0.obs;
  final RxBool _isLoading = false.obs;
  final RxString _statusMessage = ''.obs;
  final RxList<String> _recentlyBlockedApps = <String>[].obs;

  // Getters for UI state
  int get selectedTabIndex => _selectedTabIndex.value;

  bool get isLoading => _isLoading.value;

  String get statusMessage => _statusMessage.value;

  List<String> get recentlyBlockedApps => _recentlyBlockedApps;

  // Computed properties
  List<BlockingRule> get activeRules =>
      rules.where((rule) => rule.isEnabled).toList();

  List<BlockingRule> get timeBasedRules => rules
      .where((rule) => rule.timeStart != null && rule.timeEnd != null)
      .toList();

  List<BlockingRule> get usageBasedRules =>
      rules.where((rule) => rule.usageDurationLimit != null).toList();

  List<BlockingRule> get aiGeneratedRules =>
      rules.where((rule) => rule.isAiGenerated).toList();

  @override
  void onInit() {
    super.onInit();
    _setupRealtimeUpdates();
    _loadInitialData();
  }

  void _setupRealtimeUpdates() {
    // Listen to changes in blocked apps and update recent list
    ever(currentlyBlockedApps, (Map<String, BlockReason> blockedApps) {
      _updateRecentlyBlockedApps(blockedApps.keys.toList());
    });

    // Listen to rule changes and show status updates
    ever(rules, (List<BlockingRule> rulesList) {
      _updateStatusMessage('Rules updated (${rulesList.length} total)');
    });
  }

  void _loadInitialData() async {
    _setLoading(true);
    try {
      // Initial data is loaded by the service, just update status
      _updateStatusMessage('Blocking system ready');
    } catch (e) {
      _updateStatusMessage('Error loading blocking rules: $e');
    } finally {
      _setLoading(false);
    }
  }

  // ===================== MANUAL BLOCKING METHODS =====================

  Future<bool> manuallyBlockApp(String packageName, [String? reason]) async {
    _setLoading(true);
    try {
      final success = await _blockingService.manuallyBlockApp(
        packageName,
        reason,
      );
      if (success) {
        _updateStatusMessage('App blocked successfully');
        _addToRecentlyBlocked(packageName);
      } else {
        _updateStatusMessage('Failed to block app - check permissions');
      }
      return success;
    } catch (e) {
      _updateStatusMessage('Error blocking app: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> manuallyUnblockApp(String packageName) async {
    _setLoading(true);
    try {
      final success = await _blockingService.manuallyUnblockApp(packageName);
      if (success) {
        _updateStatusMessage('App unblocked successfully');
        _removeFromRecentlyBlocked(packageName);
      } else {
        _updateStatusMessage('Failed to unblock app - check permissions');
      }
      return success;
    } catch (e) {
      _updateStatusMessage('Error unblocking app: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ===================== RULE MANAGEMENT METHODS =====================

  Future<bool> addRule(BlockingRule rule) async {
    _setLoading(true);
    try {
      final success = await _blockingService.addRule(rule);
      if (success) {
        _updateStatusMessage('Rule "${rule.name}" added successfully');
      } else {
        _updateStatusMessage('Failed to add rule - check permissions');
      }
      return success;
    } catch (e) {
      _updateStatusMessage('Error adding rule: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateRule(String ruleId, BlockingRule updatedRule) async {
    _setLoading(true);
    try {
      final success = await _blockingService.updateRule(ruleId, updatedRule);
      if (success) {
        _updateStatusMessage('Rule "${updatedRule.name}" updated successfully');
      } else {
        _updateStatusMessage('Failed to update rule - check permissions');
      }
      return success;
    } catch (e) {
      _updateStatusMessage('Error updating rule: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> removeRule(String ruleId) async {
    _setLoading(true);
    try {
      final rule = rules.firstWhereOrNull((r) => r.id == ruleId);
      final success = await _blockingService.removeRule(ruleId);
      if (success) {
        _updateStatusMessage(
          'Rule "${rule?.name ?? ruleId}" removed successfully',
        );
      } else {
        _updateStatusMessage('Failed to remove rule - check permissions');
      }
      return success;
    } catch (e) {
      _updateStatusMessage('Error removing rule: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> toggleRule(String ruleId) async {
    try {
      final rule = rules.firstWhereOrNull((r) => r.id == ruleId);
      if (rule == null) return false;

      final success = await _blockingService.toggleRule(ruleId);
      if (success) {
        final newStatus = rule.isEnabled ? 'disabled' : 'enabled';
        _updateStatusMessage('Rule "${rule.name}" $newStatus');
      }
      return success;
    } catch (e) {
      _updateStatusMessage('Error toggling rule: $e');
      return false;
    }
  }

  // ===================== FACTORY METHODS FOR CREATING RULES =====================

  Future<bool> createTimeBasedRule({
    required String name,
    required String packageName,
    required TimeOfDay timeStart,
    required TimeOfDay timeEnd,
    List<int>? daysOfWeek,
  }) async {
    try {
      final currentUser = await _getCurrentUser();
      if (currentUser == null) {
        _updateStatusMessage('User not authenticated');
        return false;
      }

      final rule = BlockingRule.createTimeBasedRule(
        name: name,
        packageName: packageName,
        timeStart: timeStart,
        timeEnd: timeEnd,
        daysOfWeek: daysOfWeek ?? [1, 2, 3, 4, 5, 6, 7],
        // All days by default
        createdByUserId: currentUser.id,
      );

      return await addRule(rule);
    } catch (e) {
      _updateStatusMessage('Error creating time-based rule: $e');
      return false;
    }
  }

  Future<bool> createUsageLimitRule({
    required String name,
    required String? packageName,
    required Duration usageDurationLimit,
    List<int>? daysOfWeek,
    RuleTargetType targetType = RuleTargetType.specificApp,
    AppCategory? targetCategory,
  }) async {
    try {
      final currentUser = await _getCurrentUser();
      if (currentUser == null) {
        _updateStatusMessage('User not authenticated');
        return false;
      }

      final rule = BlockingRule.createUsageLimitRule(
        name: name,
        packageName: packageName,
        usageDurationLimit: usageDurationLimit,
        daysOfWeek: daysOfWeek ?? [1, 2, 3, 4, 5, 6, 7],
        createdByUserId: currentUser.id,
        targetType: targetType,
        targetCategory: targetCategory?.name,
      );

      return await addRule(rule);
    } catch (e) {
      _updateStatusMessage('Error creating usage limit rule: $e');
      return false;
    }
  }

  Future<bool> createCategoryRule({
    required String name,
    required AppCategory targetCategory,
    required Duration usageDurationLimit,
    List<int>? daysOfWeek,
    TimeOfDay? timeStart,
    TimeOfDay? timeEnd,
  }) async {
    try {
      final currentUser = await _getCurrentUser();
      if (currentUser == null) {
        _updateStatusMessage('User not authenticated');
        return false;
      }

      final rule = BlockingRule.createCategoryRule(
        name: name,
        targetCategory: targetCategory.name,
        usageDurationLimit: usageDurationLimit,
        daysOfWeek: daysOfWeek ?? [1, 2, 3, 4, 5, 6, 7],
        createdByUserId: currentUser.id,
        timeStart: timeStart,
        timeEnd: timeEnd,
      );

      return await addRule(rule);
    } catch (e) {
      _updateStatusMessage('Error creating category rule: $e');
      return false;
    }
  }

  // ===================== QUERY METHODS =====================

  bool isAppBlocked(String packageName) {
    return _blockingService.isAppBlocked(packageName);
  }

  BlockReason? getBlockReason(String packageName) {
    return _blockingService.getBlockReason(packageName);
  }

  String getBlockMessage(String packageName) {
    return _blockingService.getBlockMessage(packageName);
  }

  List<BlockingRule> getRulesForApp(String packageName) {
    return _blockingService.getActiveRulesForApp(packageName);
  }

  List<AppBlockEvent> getRecentBlockEvents([int days = 7]) {
    return _blockingService.getRecentBlockEvents(days);
  }

  List<BlockingRule> getRulesByCategory(String category) {
    return rules.where((rule) => rule.targetCategory == category).toList();
  }

  List<BlockingRule> getRulesByTargetType(RuleTargetType targetType) {
    return rules.where((rule) => rule.targetType == targetType).toList();
  }

  // ===================== ADMIN/CONTROL METHODS =====================

  Future<void> enableBlocking() async {
    await _blockingService.enableBlocking();
    _updateStatusMessage('Blocking system enabled');
  }

  Future<void> disableBlocking() async {
    await _blockingService.disableBlocking();
    _updateStatusMessage('Blocking system disabled');
  }

  Future<void> clearAllRules() async {
    try {
      await _blockingService.clearAllRules();
      _updateStatusMessage('All rules cleared');
    } catch (e) {
      _updateStatusMessage('Error clearing rules: $e');
    }
  }

  // ===================== STATISTICS METHODS =====================

  int get totalActiveRules => activeRules.length;

  int get totalManualBlocks => manualBlocks.length;

  int get totalCurrentlyBlockedApps => currentlyBlockedApps.length;

  Map<BlockReason, int> getBlockedAppsBreakdown() {
    final breakdown = <BlockReason, int>{
      BlockReason.manual: 0,
      BlockReason.timeRestriction: 0,
      BlockReason.usageLimit: 0,
      BlockReason.aiAddictionProtection: 0,
    };

    currentlyBlockedApps.forEach((app, reason) {
      breakdown[reason] = (breakdown[reason] ?? 0) + 1;
    });

    return breakdown;
  }

  // ===================== UI HELPER METHODS =====================

  void setSelectedTab(int index) {
    _selectedTabIndex.value = index;
  }

  String getFormattedDaysOfWeek(List<int> daysOfWeek) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    if (daysOfWeek.length == 7) return 'Every day';
    if (daysOfWeek.toSet().containsAll([1, 2, 3, 4, 5]) &&
        !daysOfWeek.contains(6) &&
        !daysOfWeek.contains(7)) {
      return 'Weekdays';
    }
    if (daysOfWeek.toSet().containsAll([6, 7]) && daysOfWeek.length == 2) {
      return 'Weekends';
    }

    return daysOfWeek.map((day) => dayNames[day - 1]).join(', ');
  }

  String getFormattedTimeRange(TimeOfDay? start, TimeOfDay? end) {
    if (start == null || end == null) return 'No time restriction';
    return '${start.format(Get.context!)} - ${end.format(Get.context!)}';
  }

  String getFormattedDuration(Duration? duration) {
    if (duration == null) return 'No limit';

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours == 0) {
      return '${minutes}m';
    } else if (minutes == 0) {
      return '${hours}h';
    } else {
      return '${hours}h ${minutes}m';
    }
  }

  // ===================== PRIVATE HELPER METHODS =====================

  void _setLoading(bool loading) {
    _isLoading.value = loading;
  }

  void _updateStatusMessage(String message) {
    _statusMessage.value = message;
    debugPrint('🎛️ BlockingController: $message');

    // Clear status message after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (_statusMessage.value == message) {
        _statusMessage.value = '';
      }
    });
  }

  void _updateRecentlyBlockedApps(List<String> blockedApps) {
    _recentlyBlockedApps.value = blockedApps.take(10).toList(); // Keep last 10
  }

  void _addToRecentlyBlocked(String packageName) {
    if (!_recentlyBlockedApps.contains(packageName)) {
      _recentlyBlockedApps.insert(0, packageName);
      if (_recentlyBlockedApps.length > 10) {
        _recentlyBlockedApps.removeLast();
      }
    }
  }

  void _removeFromRecentlyBlocked(String packageName) {
    _recentlyBlockedApps.remove(packageName);
  }

  // ===================== PERMISSION METHODS =====================

  /// Check if we have required permissions for app blocking
  Future<bool> hasBlockingPermissions() async {
    return await _blockingService.hasBlockingPermissions();
  }

  /// Request permissions for app blocking
  Future<bool> requestBlockingPermissions() async {
    _setLoading(true);
    try {
      final success = await _blockingService.requestBlockingPermissions();
      if (success) {
        _updateStatusMessage('Blocking permissions granted');
      } else {
        _updateStatusMessage('Failed to get blocking permissions');
      }
      return success;
    } catch (e) {
      _updateStatusMessage('Error requesting permissions: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get status information from AppBlockingService
  Map<String, dynamic> getAppBlockingStatus() {
    return _blockingService.getAppBlockingStatus();
  }

  /// Check if app blocking service is active
  bool get isAppBlockingActive {
    final status = getAppBlockingStatus();
    return status['isBlockingActive'] as bool? ?? false;
  }

  Future<AppUser?> _getCurrentUser() async {
    // This would typically get the current user from the auth service
    // For now, return a placeholder - this should be implemented when auth service is available
    // try {
    //   return AppUser(
    //     id: 'demo_user',
    //     firstName: 'Demo',
    //     lastName: 'User',
    //     email: 'demo@example.com',
    //     dateOfBirth: DateTime(1990, 1, 1),
    //     userType: UserType.parent,
    //     createdAt: DateTime.now(),
    //     updatedAt: DateTime.now(),
    //   );
    // } catch (e) {
    //   debugPrint('Error getting current user: $e');
    //   return null;
    // }
    if (authService.currentUser.value != null) {
      return authService.currentUser.value;
    } else {
      return null;
    }
  }
}
