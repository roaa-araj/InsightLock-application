import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:awesome_notifications/awesome_notifications.dart';

class NotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final RxBool _notificationsEnabled = true.obs;

  bool get notificationsEnabled => _notificationsEnabled.value;

  @override
  void onInit() {
    super.onInit();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    // Initialize local notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
      },
    );

    // Initialize awesome notifications
    await AwesomeNotifications().initialize(null, [
      NotificationChannel(
        channelKey: 'usage_reminders',
        channelName: 'Usage Reminders',
        channelDescription: 'Reminders about screen time usage',
        defaultColor: const Color(0xFF9D50DD),
        ledColor: const Color(0xFF9D50DD),
        importance: NotificationImportance.High,
        channelShowBadge: true,
      ),
      NotificationChannel(
        channelKey: 'parental_alerts',
        channelName: 'Parental Alerts',
        channelDescription: 'Alerts for parents about child activity',
        defaultColor: const Color(0xFF9D50DD),
        ledColor: const Color(0xFF9D50DD),
        importance: NotificationImportance.High,
        channelShowBadge: true,
      ),
    ]);
  }

  Future<void> requestPermissions() async {
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await AwesomeNotifications().requestPermissionToSendNotifications();
  }

  Future<void> showUsageReminder({
    required String title,
    required String body,
    int? delayMinutes,
  }) async {
    if (!notificationsEnabled) return;

    final DateTime scheduledTime = delayMinutes != null
        ? DateTime.now().add(Duration(minutes: delayMinutes))
        : DateTime.now();

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: 'usage_reminders',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
      ),
      schedule: delayMinutes != null
          ? NotificationCalendar.fromDate(date: scheduledTime)
          : null,
    );
  }

  Future<void> showBreakReminder() async {
    await showUsageReminder(
      title: 'Time for a Break!',
      body:
          'You\'ve been using your phone for a while. Take a 5-minute break to rest your eyes.',
    );
  }

  Future<void> showDailyLimitWarning(Duration remainingTime) async {
    final hours = remainingTime.inHours;
    final minutes = remainingTime.inMinutes.remainder(60);

    await showUsageReminder(
      title: 'Screen Time Warning',
      body: 'You have ${hours}h ${minutes}m of screen time left for today.',
    );
  }

  Future<void> showParentalAlert({
    required String childName,
    required String alertType,
    required String details,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: 'parental_alerts',
        title: 'Alert: $childName',
        body: '$alertType - $details',
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }

  Future<void> showAppLimitExceeded(String childName, String appName) async {
    await showParentalAlert(
      childName: childName,
      alertType: 'App Limit Exceeded',
      details: '$childName has exceeded the time limit for $appName',
    );
  }

  Future<void> showUsageSpikeAlert(
    String childName,
    Duration spikeAmount,
  ) async {
    await showParentalAlert(
      childName: childName,
      alertType: 'Usage Spike Detected',
      details:
          '$childName\'s screen time increased by ${spikeAmount.inMinutes} minutes',
    );
  }

  Future<void> showNewAppInstalled(String childName, String appName) async {
    await showParentalAlert(
      childName: childName,
      alertType: 'New App Installed',
      details: '$childName installed $appName',
    );
  }

  Future<void> scheduleDailyReport() async {
    // Schedule daily report at 8 PM
    final now = DateTime.now();
    final scheduledTime = DateTime(now.year, now.month, now.day, 20, 0);

    if (scheduledTime.isBefore(now)) {
      // If it's already past 8 PM, schedule for tomorrow
      scheduledTime.add(const Duration(days: 1));
    }

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 999,
        // Fixed ID for daily report
        channelKey: 'usage_reminders',
        title: 'Daily Digital Wellbeing Report',
        body: 'Check your daily screen time summary and wellbeing score.',
        notificationLayout: NotificationLayout.Default,
      ),
      schedule: NotificationCalendar.fromDate(date: scheduledTime),
    );
  }

  Future<void> cancelAllNotifications() async {
    await AwesomeNotifications().cancelAll();
    await _localNotifications.cancelAll();
  }

  void toggleNotifications() {
    _notificationsEnabled.value = !_notificationsEnabled.value;
  }

  Future<List<NotificationModel>> getPendingNotifications() async {
    return await AwesomeNotifications().listScheduledNotifications();
  }
}
