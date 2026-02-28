import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:phone_adiction_application/features/usage_monitoring/services/usage_tracking_service.dart';
import 'package:phone_adiction_application/services/ai_behavior_service.dart';
import 'package:phone_adiction_application/models/ai_insights.dart';

enum NotificationType {
  usageWarning,
  goalReminder,
  breakSuggestion,
  focusMode,
  parentalAlert,
  aiInsight,
  weeklyReport,
  appLimit,
}

class NotificationData {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime timestamp;
  final Map<String, dynamic> payload;

  NotificationData({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    this.payload = const {},
  });
}

class EnhancedNotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final UsageTrackingService _usageService = Get.find<UsageTrackingService>();
  final AIBehaviorService _aiService = Get.find<AIBehaviorService>();

  final RxBool _notificationsEnabled = true.obs;
  final RxBool _intelligentNotifications = true.obs;
  final RxBool _parentalNotifications = false.obs;
  final RxList<NotificationData> _notificationHistory =
      <NotificationData>[].obs;

  // Notification settings
  final RxBool _usageWarningsEnabled = true.obs;
  final RxBool _breakRemindersEnabled = true.obs;
  final RxBool _aiInsightsEnabled = true.obs;
  final RxBool _weeklyReportsEnabled = true.obs;
  final RxInt _notificationFrequency = 30.obs; // minutes

  // Getters
  bool get notificationsEnabled => _notificationsEnabled.value;

  bool get intelligentNotifications => _intelligentNotifications.value;

  bool get parentalNotifications => _parentalNotifications.value;

  List<NotificationData> get notificationHistory => _notificationHistory;

  @override
  void onInit() {
    super.onInit();
    _initializeNotifications();
    _startIntelligentNotificationService();
  }

  Future<void> _initializeNotifications() async {
    // Request permissions
    await _requestPermissions();

    // Initialize local notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Initialize awesome notifications
    await AwesomeNotifications().initialize(null, [
      NotificationChannel(
        channelKey: 'usage_alerts',
        channelName: 'Usage Alerts',
        channelDescription: 'Smart usage monitoring alerts',
        defaultColor: const Color(0xFF2196F3),
        ledColor: const Color(0xFF2196F3),
        importance: NotificationImportance.High,
        channelShowBadge: true,
      ),
      NotificationChannel(
        channelKey: 'ai_insights',
        channelName: 'AI Insights',
        channelDescription: 'Personalized AI behavior insights',
        defaultColor: const Color(0xFF9C27B0),
        ledColor: const Color(0xFF9C27B0),
        importance: NotificationImportance.Default,
        channelShowBadge: true,
      ),
      NotificationChannel(
        channelKey: 'parental_alerts',
        channelName: 'Parental Alerts',
        channelDescription: 'Notifications for parents',
        defaultColor: const Color(0xFFFF5722),
        ledColor: const Color(0xFFFF5722),
        importance: NotificationImportance.Max,
        channelShowBadge: true,
      ),
      NotificationChannel(
        channelKey: 'wellness_tips',
        channelName: 'Wellness Tips',
        channelDescription: 'Digital wellness recommendations',
        defaultColor: const Color(0xFF4CAF50),
        ledColor: const Color(0xFF4CAF50),
        importance: NotificationImportance.Default,
        channelShowBadge: false,
      ),
    ]);

    print('Enhanced Notification Service initialized successfully');
  }

  Future<void> _requestPermissions() async {
    await AwesomeNotifications().isNotificationAllowed().then((
      isAllowed,
    ) async {
      if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) {
      final data = NotificationData(
        id: response.id.toString(),
        type: NotificationType.values.firstWhere(
          (type) => type.toString() == payload,
          orElse: () => NotificationType.usageWarning,
        ),
        title: '',
        body: '',
        timestamp: DateTime.now(),
      );
      _handleNotificationAction(data);
    }
  }

  void _handleNotificationAction(NotificationData notification) {
    switch (notification.type) {
      case NotificationType.usageWarning:
      case NotificationType.appLimit:
        Get.toNamed('/limits');
        break;
      case NotificationType.goalReminder:
        Get.toNamed('/settings');
        break;
      case NotificationType.breakSuggestion:
        _showBreakDialog();
        break;
      case NotificationType.focusMode:
        Get.toNamed('/blocking');
        break;
      case NotificationType.aiInsight:
        Get.toNamed('/dashboard');
        break;
      case NotificationType.weeklyReport:
        Get.toNamed('/reports');
        break;
      case NotificationType.parentalAlert:
        Get.toNamed('/parental');
        break;
    }
  }

  /// Start the intelligent notification service that monitors usage patterns
  void _startIntelligentNotificationService() {
    if (!_intelligentNotifications.value) return;

    // Check every 5 minutes for notification opportunities
    _schedulePeriodicCheck();
  }

  void _schedulePeriodicCheck() {
    Future.delayed(const Duration(minutes: 5), () async {
      if (_intelligentNotifications.value) {
        await _checkForNotificationTriggers();
        _schedulePeriodicCheck(); // Schedule next check
      }
    });
  }

  Future<void> _checkForNotificationTriggers() async {
    try {
      final currentUsage = _usageService.totalScreenTimeToday;
      final dailyGoal = _usageService.dailyGoal;
      final currentHour = DateTime.now().hour;

      // Check various trigger conditions
      await _checkUsageWarnings(currentUsage, dailyGoal);
      await _checkBreakSuggestions(currentUsage);
      await _checkNightTimeUsage(currentHour);
      await _checkAIInsightTriggers();
      await _checkGoalProgress(currentUsage, dailyGoal);
    } catch (e) {
      print('Error checking notification triggers: $e');
    }
  }

  Future<void> _checkUsageWarnings(
    Duration currentUsage,
    Duration dailyGoal,
  ) async {
    if (!_usageWarningsEnabled.value) return;

    final usagePercentage = currentUsage.inMinutes / dailyGoal.inMinutes;

    // Warning at 80% of daily goal
    if (usagePercentage >= 0.8 && usagePercentage < 0.85) {
      await _sendUsageWarning(
        'Approaching Daily Limit',
        'You\'ve used ${(usagePercentage * 100).toInt()}% of your daily screen time goal.',
        NotificationType.usageWarning,
      );
    }
    // Critical warning at 100% of daily goal
    else if (usagePercentage >= 1.0 && usagePercentage < 1.1) {
      await _sendUsageWarning(
        'Daily Goal Exceeded',
        'You\'ve exceeded your daily screen time goal. Consider taking a break.',
        NotificationType.goalReminder,
      );
    }
  }

  Future<void> _checkBreakSuggestions(Duration currentUsage) async {
    if (!_breakRemindersEnabled.value) return;

    // Suggest breaks every 2 hours of continuous usage
    final continuousUsage = await _getContinuousUsageTime();
    if (continuousUsage.inMinutes >= 120 && continuousUsage.inMinutes < 125) {
      await _sendBreakSuggestion();
    }
  }

  Future<void> _checkNightTimeUsage(int currentHour) async {
    // Late night usage warnings (after 10 PM)
    if (currentHour >= 22 && currentHour <= 23) {
      final currentUsage = _usageService.totalScreenTimeToday;
      if (currentUsage.inMinutes > 30) {
        // More than 30 minutes after 10 PM
        await _sendNightTimeWarning();
      }
    }
  }

  Future<void> _checkAIInsightTriggers() async {
    if (!_aiInsightsEnabled.value) return;

    try {
      final insights = await _aiService.generateDailyInsights();

      // Send notification for heavy or addictive behavior
      if (insights.behaviorClassification.value ==
          BehaviorClassification.heavyUser
      // ||
      // insights.behaviorClassification == BehaviorClassification.additiveUser
      ) {
        await _sendAIInsightNotification(insights);
      }
    } catch (e) {
      print('Error checking AI insights: $e');
    }
  }

  Future<void> _checkGoalProgress(
    Duration currentUsage,
    Duration dailyGoal,
  ) async {
    final progress = currentUsage.inMinutes / dailyGoal.inMinutes;
    final currentHour = DateTime.now().hour;

    // Motivational notification when on track (check at noon and 6 PM)
    if ((currentHour == 12 || currentHour == 18) && progress < 0.5) {
      await _sendMotivationalNotification();
    }
  }

  /// Send different types of notifications
  Future<void> _sendUsageWarning(
    String title,
    String body,
    NotificationType type,
  ) async {
    final notification = NotificationData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      title: title,
      body: body,
      timestamp: DateTime.now(),
    );

    await _sendNotification(notification, 'usage_alerts');
    _addToHistory(notification);
  }

  Future<void> _sendBreakSuggestion() async {
    final suggestions = [
      'Take a 5-minute walk to rest your eyes',
      'Try some deep breathing exercises',
      'Stretch your neck and shoulders',
      'Look at something 20 feet away for 20 seconds',
      'Stay hydrated - drink some water',
    ];

    final suggestion =
        suggestions[DateTime.now().millisecond % suggestions.length];

    final notification = NotificationData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.breakSuggestion,
      title: 'Time for a Break!',
      body: suggestion,
      timestamp: DateTime.now(),
    );

    await _sendNotification(notification, 'wellness_tips');
    _addToHistory(notification);
  }

  Future<void> _sendNightTimeWarning() async {
    final notification = NotificationData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.usageWarning,
      title: 'Late Night Usage Alert',
      body:
          'Consider reducing screen time before bed for better sleep quality.',
      timestamp: DateTime.now(),
    );

    await _sendNotification(notification, 'usage_alerts');
    _addToHistory(notification);
  }

  Future<void> _sendAIInsightNotification(AIInsights insights) async {
    String title = 'AI Insight';
    String body = insights.primaryInsight;

    switch (insights.behaviorClassification.value) {
      // case BehaviorClassification.heavyUser:
      //   title = 'Heavy Usage Pattern Detected';
      //   break;
      case BehaviorClassification.heavyUser:
        title = 'Concerning Pattern Detected';
        body =
            'Your usage patterns suggest potential addiction risk. Consider taking breaks.';
        break;
      case BehaviorClassification.moderateUser:
        title = 'Usage Pattern Alert';
        break;
      default:
        return; // Don't send notifications for light/unknown users
    }

    final notification = NotificationData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.aiInsight,
      title: title,
      body: body,
      timestamp: DateTime.now(),
      payload: {'insights': insights.toJson()},
    );

    await _sendNotification(notification, 'ai_insights');
    _addToHistory(notification);
  }

  Future<void> _sendMotivationalNotification() async {
    final messages = [
      'Great job staying within your screen time goals today! 🎉',
      'You\'re on track with your digital wellness goals! 👍',
      'Excellent self-control with your device usage today! 🌟',
      'Keep up the good work with your balanced screen time! ✨',
    ];

    final message = messages[DateTime.now().millisecond % messages.length];

    final notification = NotificationData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.goalReminder,
      title: 'Well Done!',
      body: message,
      timestamp: DateTime.now(),
    );

    await _sendNotification(notification, 'wellness_tips');
    _addToHistory(notification);
  }

  /// Parental notification methods
  Future<void> sendParentalAlert({
    required String title,
    required String body,
    required String childName,
    Map<String, dynamic> data = const {},
  }) async {
    if (!_parentalNotifications.value) return;

    final notification = NotificationData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NotificationType.parentalAlert,
      title: title,
      body: body,
      timestamp: DateTime.now(),
      payload: {'childName': childName, ...data},
    );

    await _sendNotification(notification, 'parental_alerts');
    _addToHistory(notification);
  }

  Future<void> sendAppLimitExceeded(String appName, String childName) async {
    await sendParentalAlert(
      title: 'App Limit Exceeded',
      body: '$childName has exceeded the time limit for $appName',
      childName: childName,
      data: {'appName': appName, 'type': 'limit_exceeded'},
    );
  }

  Future<void> sendNewAppInstalled(String appName, String childName) async {
    await sendParentalAlert(
      title: 'New App Installed',
      body: '$childName installed $appName. Review and set limits if needed.',
      childName: childName,
      data: {'appName': appName, 'type': 'new_app'},
    );
  }

  Future<void> sendUsageSpike(String childName, int percentageIncrease) async {
    await sendParentalAlert(
      title: 'Usage Spike Detected',
      body: '$childName\'s screen time increased by $percentageIncrease% today',
      childName: childName,
      data: {'percentage': percentageIncrease, 'type': 'usage_spike'},
    );
  }

  Future<void> sendWeeklyReport(
    String childName,
    Map<String, dynamic> reportData,
  ) async {
    final wellbeingScore = reportData['wellbeingScore'] ?? 0;
    await sendParentalAlert(
      title: 'Weekly Report: $childName',
      body: 'This week\'s Digital Wellbeing Score: $wellbeingScore/100',
      childName: childName,
      data: {'report': reportData, 'type': 'weekly_report'},
    );
  }

  /// Public method to send custom notifications
  Future<void> sendCustomNotification({
    required String title,
    required String body,
    required String channelKey,
    required NotificationType type,
    Map<String, dynamic>? payload,
  }) async {
    final notification = NotificationData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      title: title,
      body: body,
      timestamp: DateTime.now(),
      payload: payload ?? {},
    );

    await _sendNotification(notification, channelKey);
    _addToHistory(notification);
  }

  /// Simplified method to show notifications
  Future<void> showNotification({
    required String title,
    required String message,
    required NotificationType notificationType,
  }) async {
    await sendCustomNotification(
      title: title,
      body: message,
      channelKey: 'usage_alerts',
      type: notificationType,
    );
  }

  /// Core notification sending method
  Future<void> _sendNotification(
    NotificationData notification,
    String channelKey,
  ) async {
    if (!_notificationsEnabled.value) return;

    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: int.parse(notification.id),
          channelKey: channelKey,
          title: notification.title,
          body: notification.body,
          payload: {
            'type': notification.type.toString(),
            ...notification.payload,
          },
          notificationLayout: NotificationLayout.Default,
          wakeUpScreen: true,
          category: NotificationCategory.Reminder,
        ),
      );
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  void _addToHistory(NotificationData notification) {
    _notificationHistory.insert(0, notification);

    // Keep only last 50 notifications
    if (_notificationHistory.length > 50) {
      _notificationHistory.removeRange(50, _notificationHistory.length);
    }
  }

  void _showBreakDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Break Time! 🧘‍♀️'),
        content: const Text(
          'You\'ve been using your device for a while. Taking regular breaks helps maintain focus and reduces eye strain.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Later')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              // Start focus mode or break timer
            },
            child: const Text('Take Break'),
          ),
        ],
      ),
    );
  }

  /// Helper methods
  Future<Duration> _getContinuousUsageTime() async {
    // This would calculate continuous usage time from usage data
    // For now, return a mock value
    return const Duration(minutes: 90);
  }

  /// Settings methods
  void toggleNotifications(bool enabled) {
    _notificationsEnabled.value = enabled;
  }

  void toggleIntelligentNotifications(bool enabled) {
    _intelligentNotifications.value = enabled;
    if (enabled) {
      _startIntelligentNotificationService();
    }
  }

  void toggleParentalNotifications(bool enabled) {
    _parentalNotifications.value = enabled;
  }

  void updateNotificationSettings({
    bool? usageWarnings,
    bool? breakReminders,
    bool? aiInsights,
    bool? weeklyReports,
    int? frequency,
  }) {
    if (usageWarnings != null) _usageWarningsEnabled.value = usageWarnings;
    if (breakReminders != null) _breakRemindersEnabled.value = breakReminders;
    if (aiInsights != null) _aiInsightsEnabled.value = aiInsights;
    if (weeklyReports != null) _weeklyReportsEnabled.value = weeklyReports;
    if (frequency != null) _notificationFrequency.value = frequency;
  }

  /// Cleanup
  void clearNotificationHistory() {
    _notificationHistory.clear();
  }

  Future<void> cancelAllNotifications() async {
    await AwesomeNotifications().cancelAll();
  }

  @override
  void onClose() {
    cancelAllNotifications();
    super.onClose();
  }
}
