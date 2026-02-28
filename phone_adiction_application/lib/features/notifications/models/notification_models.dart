import 'package:hive_ce/hive.dart';

part 'notification_models.g.dart';

@HiveType(typeId: 6)
class NotificationSettings {
  @HiveField(0)
  final bool usageRemindersEnabled;

  @HiveField(1)
  final bool breakRemindersEnabled;

  @HiveField(2)
  final bool parentalAlertsEnabled;

  @HiveField(3)
  final bool dailyReportsEnabled;

  @HiveField(4)
  final int breakReminderInterval; // minutes

  @HiveField(5)
  final int dailyReportTime; // hour of day (0-23)

  const NotificationSettings({
    this.usageRemindersEnabled = true,
    this.breakRemindersEnabled = true,
    this.parentalAlertsEnabled = true,
    this.dailyReportsEnabled = true,
    this.breakReminderInterval = 60,
    this.dailyReportTime = 20,
  });

  factory NotificationSettings.fromMap(Map<String, dynamic> map) {
    return NotificationSettings(
      usageRemindersEnabled: map['usageRemindersEnabled'] as bool? ?? true,
      breakRemindersEnabled: map['breakRemindersEnabled'] as bool? ?? true,
      parentalAlertsEnabled: map['parentalAlertsEnabled'] as bool? ?? true,
      dailyReportsEnabled: map['dailyReportsEnabled'] as bool? ?? true,
      breakReminderInterval: map['breakReminderInterval'] as int? ?? 60,
      dailyReportTime: map['dailyReportTime'] as int? ?? 20,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'usageRemindersEnabled': usageRemindersEnabled,
      'breakRemindersEnabled': breakRemindersEnabled,
      'parentalAlertsEnabled': parentalAlertsEnabled,
      'dailyReportsEnabled': dailyReportsEnabled,
      'breakReminderInterval': breakReminderInterval,
      'dailyReportTime': dailyReportTime,
    };
  }
}

@HiveType(typeId: 7)
class NotificationHistory {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String body;

  @HiveField(3)
  final DateTime sentAt;

  @HiveField(4)
  final String type; // 'usage', 'parental', 'system'

  @HiveField(5)
  final bool wasRead;

  const NotificationHistory({
    required this.id,
    required this.title,
    required this.body,
    required this.sentAt,
    required this.type,
    this.wasRead = false,
  });

  factory NotificationHistory.fromMap(Map<String, dynamic> map) {
    return NotificationHistory(
      id: map['id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      sentAt: DateTime.parse(map['sentAt'] as String),
      type: map['type'] as String,
      wasRead: map['wasRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'sentAt': sentAt.toIso8601String(),
      'type': type,
      'wasRead': wasRead,
    };
  }
}
