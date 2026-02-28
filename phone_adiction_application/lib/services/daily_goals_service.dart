import 'dart:async';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:phone_adiction_application/features/authentication/services/auth_service.dart';
import 'package:phone_adiction_application/features/notifications/services/enhanced_notification_service.dart';
import 'package:phone_adiction_application/features/usage_monitoring/services/usage_tracking_service.dart';
import 'package:phone_adiction_application/models/daily_goals.dart';

class DailyGoalsService extends GetxService {
  static const String _goalsBoxName = 'daily_goals_box';

  late Box<DailyGoals> _goalsBox;
  final AuthService _authService = Get.find<AuthService>();
  final EnhancedNotificationService _notificationService =
      Get.find<EnhancedNotificationService>();
  final UsageTrackingService _usageService = Get.find<UsageTrackingService>();

  final Rx<DailyGoals?> currentGoals = Rx<DailyGoals?>(null);
  Timer? _monitoringTimer;

  // Track if we've already sent notifications today
  final Set<String> _sentNotifications = {};

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeBox();
    await _loadCurrentUserGoals();
    _startGoalsMonitoring();

    // Listen to auth changes to load different user's goals
    ever(_authService.currentUser, (_) => _loadCurrentUserGoals());
  }

  Future<void> _initializeBox() async {
    try {
      _goalsBox = await Hive.openBox<DailyGoals>(_goalsBoxName);
    } catch (e) {
      print('Error initializing daily goals box: $e');
      rethrow;
    }
  }

  Future<void> _loadCurrentUserGoals() async {
    final user = _authService.currentUser.value;
    if (user == null) {
      currentGoals.value = null;
      return;
    }

    // Load or create default goals for user
    DailyGoals? goals = _goalsBox.get(user.id);

    if (goals == null) {
      goals = DailyGoals.defaultGoals(user.id);
      await _goalsBox.put(user.id, goals);
    }

    currentGoals.value = goals;
  }

  /// Update screen time goal
  Future<void> updateScreenTimeGoal(Duration newGoal) async {
    final user = _authService.currentUser.value;
    if (user == null || currentGoals.value == null) return;

    final updatedGoals = currentGoals.value!.copyWith(
      screenTimeGoal: newGoal,
      updatedAt: DateTime.now(),
    );

    await _goalsBox.put(user.id, updatedGoals);
    currentGoals.value = updatedGoals;

    // Also update the usage controller's daily goal for backward compatibility
    _usageService.updateDailyGoal(newGoal);

    print(
      'Screen time goal updated to: ${updatedGoals.screenTimeGoalFormatted}',
    );
  }

  /// Update focus time goal
  Future<void> updateFocusTimeGoal(Duration newGoal) async {
    final user = _authService.currentUser.value;
    if (user == null || currentGoals.value == null) return;

    final updatedGoals = currentGoals.value!.copyWith(
      focusTimeGoal: newGoal,
      updatedAt: DateTime.now(),
    );

    await _goalsBox.put(user.id, updatedGoals);
    currentGoals.value = updatedGoals;

    print('Focus time goal updated to: ${updatedGoals.focusTimeGoalFormatted}');
  }

  /// Update break frequency
  Future<void> updateBreakFrequency(Duration newFrequency) async {
    final user = _authService.currentUser.value;
    if (user == null || currentGoals.value == null) return;

    final updatedGoals = currentGoals.value!.copyWith(
      breakFrequency: newFrequency,
      updatedAt: DateTime.now(),
    );

    await _goalsBox.put(user.id, updatedGoals);
    currentGoals.value = updatedGoals;

    print(
      'Break frequency updated to: ${updatedGoals.breakFrequencyFormatted}',
    );
  }

  /// Update all goals at once
  Future<void> updateAllGoals({
    Duration? screenTimeGoal,
    Duration? focusTimeGoal,
    Duration? breakFrequency,
  }) async {
    final user = _authService.currentUser.value;
    if (user == null || currentGoals.value == null) return;

    final updatedGoals = currentGoals.value!.copyWith(
      screenTimeGoal: screenTimeGoal ?? currentGoals.value!.screenTimeGoal,
      focusTimeGoal: focusTimeGoal ?? currentGoals.value!.focusTimeGoal,
      breakFrequency: breakFrequency ?? currentGoals.value!.breakFrequency,
      updatedAt: DateTime.now(),
    );

    await _goalsBox.put(user.id, updatedGoals);
    currentGoals.value = updatedGoals;

    if (screenTimeGoal != null) {
      _usageService.updateDailyGoal(screenTimeGoal);
    }
  }

  /// Start monitoring goals
  void _startGoalsMonitoring() {
    // Check every 5 minutes
    _monitoringTimer?.cancel();
    _monitoringTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _checkGoals();
    });

    // Initial check
    Future.delayed(const Duration(seconds: 10), () => _checkGoals());

    // Reset sent notifications at midnight
    _scheduleNotificationReset();
  }

  /// Check if any goals have been exceeded and send notifications
  Future<void> _checkGoals() async {
    if (currentGoals.value == null) return;

    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month}-${today.day}';

    // Check screen time goal
    final screenTime = _usageService.totalScreenTimeToday;
    if (screenTime >= currentGoals.value!.screenTimeGoal) {
      final notificationKey = 'screentime_$dateKey';
      if (!_sentNotifications.contains(notificationKey)) {
        await _sendScreenTimeExceededNotification(screenTime);
        _sentNotifications.add(notificationKey);
      }
    }

    // Check focus time goal
    final focusTime = _usageService.focusTimeToday.value;
    if (focusTime < currentGoals.value!.focusTimeGoal) {
      // Check if we should remind about focus time (e.g., at 6 PM)
      if (today.hour == 18 && today.minute < 10) {
        final notificationKey = 'focustime_$dateKey';
        if (!_sentNotifications.contains(notificationKey)) {
          await _sendFocusTimeReminderNotification(focusTime);
          _sentNotifications.add(notificationKey);
        }
      }
    }

    // Check break frequency
    await _checkBreakFrequency();
  }

  /// Send notification when screen time goal is exceeded
  Future<void> _sendScreenTimeExceededNotification(Duration currentTime) async {
    final goals = currentGoals.value;
    if (goals == null) return;

    final exceeded = currentTime - goals.screenTimeGoal;
    await _notificationService.sendCustomNotification(
      title: '⏰ Screen Time Goal Exceeded',
      body:
          'You\'ve exceeded your daily goal of ${goals.screenTimeGoalFormatted} by ${goals.formatDuration(exceeded)}. Consider taking a break!',
      channelKey: 'usage_alerts',
      type: NotificationType.goalReminder,
    );
  }

  /// Send reminder about focus time goal
  Future<void> _sendFocusTimeReminderNotification(Duration currentFocus) async {
    final goals = currentGoals.value;
    if (goals == null) return;

    final remaining = goals.focusTimeGoal - currentFocus;
    if (remaining > Duration.zero) {
      await _notificationService.sendCustomNotification(
        title: '🎯 Focus Time Reminder',
        body:
            'You still need ${goals.formatDuration(remaining)} of focus time to reach your daily goal of ${goals.focusTimeGoalFormatted}.',
        channelKey: 'wellness_tips',
        type: NotificationType.goalReminder,
      );
    }
  }

  /// Check if user should take a break based on break frequency
  Future<void> _checkBreakFrequency() async {
    final goals = currentGoals.value;
    if (goals == null) return;

    final screenTime = _usageService.totalScreenTimeToday;
    final breakFrequencyMinutes = goals.breakFrequency.inMinutes;

    // Check if user has been using device continuously
    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month}-${today.day}';

    // Send break reminder if screen time is a multiple of break frequency
    final screenTimeMinutes = screenTime.inMinutes;
    if (screenTimeMinutes > 0 &&
        screenTimeMinutes % breakFrequencyMinutes <= 5) {
      final notificationKey =
          'break_${dateKey}_${screenTimeMinutes ~/ breakFrequencyMinutes}';
      if (!_sentNotifications.contains(notificationKey)) {
        await _sendBreakReminderNotification();
        _sentNotifications.add(notificationKey);
      }
    }
  }

  /// Send break reminder notification
  Future<void> _sendBreakReminderNotification() async {
    final goals = currentGoals.value;
    if (goals == null) return;

    await _notificationService.sendCustomNotification(
      title: '🧘‍♀️ Time for a Break!',
      body:
          'You\'ve been using your device for ${goals.breakFrequencyFormatted}. Take a short break to rest your eyes and mind.',
      channelKey: 'wellness_tips',
      type: NotificationType.breakSuggestion,
    );
  }

  /// Schedule notification reset at midnight
  void _scheduleNotificationReset() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final timeUntilMidnight = midnight.difference(now);

    Timer(timeUntilMidnight, () {
      _sentNotifications.clear();
      _scheduleNotificationReset(); // Schedule next reset
    });
  }

  /// Get goals for a specific user
  DailyGoals? getGoalsForUser(String userId) {
    return _goalsBox.get(userId);
  }

  @override
  void onClose() {
    _monitoringTimer?.cancel();
    super.onClose();
  }
}
