import 'package:hive_ce/hive.dart';

part 'daily_goals.g.dart';

@HiveType(typeId: 13)
class DailyGoals {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final Duration screenTimeGoal;

  @HiveField(2)
  final Duration focusTimeGoal;

  @HiveField(3)
  final Duration breakFrequency;

  @HiveField(4)
  final DateTime updatedAt;

  DailyGoals({
    required this.userId,
    required this.screenTimeGoal,
    required this.focusTimeGoal,
    required this.breakFrequency,
    required this.updatedAt,
  });

  DailyGoals copyWith({
    String? userId,
    Duration? screenTimeGoal,
    Duration? focusTimeGoal,
    Duration? breakFrequency,
    DateTime? updatedAt,
  }) {
    return DailyGoals(
      userId: userId ?? this.userId,
      screenTimeGoal: screenTimeGoal ?? this.screenTimeGoal,
      focusTimeGoal: focusTimeGoal ?? this.focusTimeGoal,
      breakFrequency: breakFrequency ?? this.breakFrequency,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'screenTimeGoal': screenTimeGoal.inMinutes,
      'focusTimeGoal': focusTimeGoal.inMinutes,
      'breakFrequency': breakFrequency.inMinutes,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DailyGoals.fromJson(Map<String, dynamic> json) {
    return DailyGoals(
      userId: json['userId'],
      screenTimeGoal: Duration(minutes: json['screenTimeGoal']),
      focusTimeGoal: Duration(minutes: json['focusTimeGoal']),
      breakFrequency: Duration(minutes: json['breakFrequency']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  /// Default goals for new users
  factory DailyGoals.defaultGoals(String userId) {
    return DailyGoals(
      userId: userId,
      screenTimeGoal: const Duration(hours: 4), // 4 hours default
      focusTimeGoal: const Duration(hours: 2, minutes: 30), // 2.5 hours default
      breakFrequency: const Duration(minutes: 90), // Every 90 minutes
      updatedAt: DateTime.now(),
    );
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    
    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    return '${minutes}m';
  }

  String get screenTimeGoalFormatted => formatDuration(screenTimeGoal);
  String get focusTimeGoalFormatted => formatDuration(focusTimeGoal);
  String get breakFrequencyFormatted => 'Every ${formatDuration(breakFrequency)}';
}
