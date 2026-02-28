import 'package:hive_ce/hive.dart';

part 'wellbeing_models.g.dart';

@HiveType(typeId: 8)
class WellbeingScore {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int score;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final Map<String, double> breakdown;

  @HiveField(4)
  final List<String> insights;

  const WellbeingScore({
    required this.id,
    required this.score,
    required this.date,
    required this.breakdown,
    required this.insights,
  });

  factory WellbeingScore.fromMap(Map<String, dynamic> map) {
    return WellbeingScore(
      id: map['id'] as String,
      score: map['score'] as int,
      date: DateTime.parse(map['date'] as String),
      breakdown: Map<String, double>.from(map['breakdown'] as Map),
      insights: List<String>.from(map['insights'] as List),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'score': score,
      'date': date.toIso8601String(),
      'breakdown': breakdown,
      'insights': insights,
    };
  }
}

@HiveType(typeId: 9)
enum AgeGroup {
  @HiveField(0)
  child, // 8-12

  @HiveField(1)
  teen, // 13-17

  @HiveField(2)
  youngAdult, // 18-25

  @HiveField(3)
  adult, // 26-40

  @HiveField(4)
  middleAge, // 41-60

  @HiveField(5)
  senior, // 61+
}

extension AgeGroupExtension on AgeGroup {
  String get displayName {
    switch (this) {
      case AgeGroup.child:
        return 'Child (8-12)';
      case AgeGroup.teen:
        return 'Teen (13-17)';
      case AgeGroup.youngAdult:
        return 'Young Adult (18-25)';
      case AgeGroup.adult:
        return 'Adult (26-40)';
      case AgeGroup.middleAge:
        return 'Middle Age (41-60)';
      case AgeGroup.senior:
        return 'Senior (61+)';
    }
  }

  AgeGroup fromAge(int age) {
    if (age >= 8 && age <= 12) return AgeGroup.child;
    if (age >= 13 && age <= 17) return AgeGroup.teen;
    if (age >= 18 && age <= 25) return AgeGroup.youngAdult;
    if (age >= 26 && age <= 40) return AgeGroup.adult;
    if (age >= 41 && age <= 60) return AgeGroup.middleAge;
    return AgeGroup.senior;
  }
}

@HiveType(typeId: 26)
class WellbeingInsight {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String category; // 'screen_time', 'sleep', 'productivity', 'social'

  @HiveField(4)
  final int priority; // 1-5, higher is more important

  @HiveField(5)
  final DateTime generatedAt;

  @HiveField(6)
  final bool wasRead;

  const WellbeingInsight({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.generatedAt,
    this.wasRead = false,
  });

  factory WellbeingInsight.fromMap(Map<String, dynamic> map) {
    return WellbeingInsight(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      priority: map['priority'] as int,
      generatedAt: DateTime.parse(map['generatedAt'] as String),
      wasRead: map['wasRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'generatedAt': generatedAt.toIso8601String(),
      'wasRead': wasRead,
    };
  }
}
