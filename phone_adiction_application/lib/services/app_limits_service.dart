import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:phone_adiction_application/models/app_limit_models.dart';
import 'package:phone_adiction_application/features/authentication/services/auth_service.dart';
import 'package:phone_adiction_application/features/usage_monitoring/services/usage_tracking_service.dart';
import 'package:phone_adiction_application/services/app_blocking_service.dart';
import 'package:phone_adiction_application/features/notifications/services/enhanced_notification_service.dart';
import 'package:phone_adiction_application/features/blocking_rules/services/blocking_rules_service.dart';

class AppLimitsService extends GetxService {
  static const String _limitsBoxName = 'app_limits_box';

  late Box<AppLimit> _limitsBox;
  late final AuthService _authService;
  late final UsageTrackingService _usageService;
  late final AppBlockingService _blockingService;
  late final EnhancedNotificationService _notificationService;
  late final BlockingRulesService _blockingRulesService;

  final RxList<AppLimit> _limits = <AppLimit>[].obs;
  final RxMap<String, Duration> _todayUsage = <String, Duration>{}.obs;
  final RxSet<String> _blockedToday = <String>{}.obs;

  List<AppLimit> get limits => _limits;
  Map<String, Duration> get todayUsage => _todayUsage;

  Timer? _monitoringTimer;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeBox();
    _initializeDependencies();
    await _loadLimits();
    _startMonitoring();
  }

  Future<void> _initializeBox() async {
    try {
      _limitsBox = await Hive.openBox<AppLimit>(_limitsBoxName);
      debugPrint('📊 App Limits box initialized');
    } catch (e) {
      debugPrint('📊 ❌ Error initializing app limits box: $e');
      rethrow;
    }
  }

  void _initializeDependencies() {
    _authService = Get.find<AuthService>();
    _usageService = Get.find<UsageTrackingService>();
    _blockingService = Get.find<AppBlockingService>();
    _notificationService = Get.find<EnhancedNotificationService>();
    _blockingRulesService = Get.find<BlockingRulesService>();
  }

  Future<void> _loadLimits() async {
    try {
      final user = _authService.currentUser.value;
      if (user == null) {
        _limits.clear();
        return;
      }

      final allLimits = _limitsBox.values.toList();
      _limits.value = allLimits
          .where((limit) => limit.createdByUserId == user.id)
          .toList();

      debugPrint('📊 Loaded ${_limits.length} app limits');
    } catch (e) {
      debugPrint('📊 ❌ Error loading limits: $e');
    }
  }

  /// Add a new app limit
  Future<bool> addLimit({
    required String packageName,
    required String appName,
    required Duration dailyLimit,
  }) async {
    try {
      final user = _authService.currentUser.value;
      if (user == null) {
        debugPrint('📊 ❌ No user logged in');
        return false;
      }

      // Check if limit already exists for this app
      final existingLimit = _limits.firstWhereOrNull(
        (limit) => limit.packageName == packageName,
      );

      if (existingLimit != null) {
        debugPrint('📊 ⚠️ Limit already exists for $packageName');
        return false;
      }

      final limit = AppLimit.create(
        packageName: packageName,
        appName: appName,
        dailyLimit: dailyLimit,
        createdByUserId: user.id,
      );

      await _limitsBox.put(limit.id, limit);
      _limits.add(limit);

      debugPrint('📊 ✅ Added limit for $appName: ${limit.dailyLimitFormatted}');
      return true;
    } catch (e) {
      debugPrint('📊 ❌ Error adding limit: $e');
      return false;
    }
  }

  /// Update an existing app limit
  Future<bool> updateLimit({
    required String limitId,
    Duration? dailyLimit,
    bool? isEnabled,
  }) async {
    try {
      final limit = _limitsBox.get(limitId);
      if (limit == null) {
        debugPrint('📊 ❌ Limit not found: $limitId');
        return false;
      }

      final updatedLimit = limit.copyWith(
        dailyLimit: dailyLimit ?? limit.dailyLimit,
        isEnabled: isEnabled ?? limit.isEnabled,
        updatedAt: DateTime.now(),
      );

      await _limitsBox.put(limitId, updatedLimit);
      
      final index = _limits.indexWhere((l) => l.id == limitId);
      if (index != -1) {
        _limits[index] = updatedLimit;
      }

      debugPrint('📊 ✅ Updated limit for ${limit.appName}');
      return true;
    } catch (e) {
      debugPrint('📊 ❌ Error updating limit: $e');
      return false;
    }
  }

  /// Remove an app limit
  Future<bool> removeLimit(String limitId) async {
    try {
      await _limitsBox.delete(limitId);
      _limits.removeWhere((limit) => limit.id == limitId);
      debugPrint('📊 ✅ Removed limit');
      return true;
    } catch (e) {
      debugPrint('📊 ❌ Error removing limit: $e');
      return false;
    }
  }

  /// Start monitoring app usage against limits
  void _startMonitoring() {
    _monitoringTimer?.cancel();
    
    // Check every minute
    _monitoringTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkLimits();
    });

    // Initial check
    Future.delayed(const Duration(seconds: 5), () => _checkLimits());

    // Reset blocked apps at midnight
    _scheduleMidnightReset();
  }

  /// Check all app limits and block if necessary
  Future<void> _checkLimits() async {
    try {
      for (final limit in _limits) {
        if (!limit.isEnabled || !limit.autoBlock) continue;

        final usage = await _getAppUsageToday(limit.packageName);
        _todayUsage[limit.packageName] = usage;

        if (usage >= limit.dailyLimit) {
          await _handleLimitExceeded(limit, usage);
        }
      }
    } catch (e) {
      debugPrint('📊 ❌ Error checking limits: $e');
    }
  }

  /// Handle when an app limit is exceeded
  Future<void> _handleLimitExceeded(AppLimit limit, Duration usage) async {
    // Check if already blocked today
    if (_blockedToday.contains(limit.packageName)) {
      return;
    }

    debugPrint('📊 ⚠️ Limit exceeded for ${limit.appName}: ${_formatDuration(usage)} / ${limit.dailyLimitFormatted}');

    // Block the app
    if (limit.autoBlock) {
      final blocked = await _blockingService.blockSpecificApp(limit.packageName);
      
      if (blocked) {
        _blockedToday.add(limit.packageName);
        
        // Send notification
        if (limit.notifyWhenBlocked) {
          await _sendBlockedNotification(limit, usage);
        }
      }
    }
  }

  /// Send notification when app is blocked
  Future<void> _sendBlockedNotification(AppLimit limit, Duration usage) async {
    try {
      await _notificationService.showNotification(
        title: '${limit.appName} Blocked',
        message: '${limit.appName} has been blocked after exceeding your daily limit of ${limit.dailyLimitFormatted}. Total usage today: ${_formatDuration(usage)}.',
        notificationType: NotificationType.appLimit,
      );

      debugPrint('📊 ✅ Sent blocked notification for ${limit.appName}');
    } catch (e) {
      debugPrint('📊 ❌ Error sending notification: $e');
    }
  }

  /// Get app usage for today
  Future<Duration> _getAppUsageToday(String packageName) async {
    try {
      final app = _usageService.appUsageList.firstWhereOrNull(
        (app) => app.packageName == packageName,
      );

      if (app != null && app.totalTimeInForeground != null) {
        return Duration(milliseconds: app.totalTimeInForeground!);
      }
    } catch (e) {
      debugPrint('📊 ⚠️ Error getting usage for $packageName: $e');
    }
    return Duration.zero;
  }

  /// Get remaining time for an app
  Duration getRemainingTime(String packageName) {
    final limit = _limits.firstWhereOrNull(
      (l) => l.packageName == packageName && l.isEnabled,
    );

    if (limit == null) {
      return const Duration(hours: 24); // No limit
    }

    final usage = _todayUsage[packageName] ?? Duration.zero;
    final remaining = limit.dailyLimit - usage;

    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Check if an app has a limit
  bool hasLimit(String packageName) {
    return _limits.any(
      (limit) => limit.packageName == packageName && limit.isEnabled,
    );
  }

  /// Get limit for an app
  AppLimit? getLimit(String packageName) {
    return _limits.firstWhereOrNull(
      (limit) => limit.packageName == packageName,
    );
  }

  /// Schedule midnight reset
  void _scheduleMidnightReset() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final duration = tomorrow.difference(now);

    Future.delayed(duration, () {
      _blockedToday.clear();
      debugPrint('📊 🔄 Reset blocked apps for new day');
      _scheduleMidnightReset();
    });
  }

  /// Format duration for display
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    return '${minutes}m';
  }

  @override
  void onClose() {
    _monitoringTimer?.cancel();
    super.onClose();
  }
}
