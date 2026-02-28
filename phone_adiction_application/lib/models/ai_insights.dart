import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

enum BehaviorClassification {
  lightUser,
  moderateUser,
  heavyUser,
  //additiveUser,
  unknown;

  @override
  String toString() {
    switch (this) {
      case BehaviorClassification.lightUser:
        return 'Light User';
      case BehaviorClassification.moderateUser:
        return 'Moderate User';
      case BehaviorClassification.heavyUser:
        return 'Heavy User';
      // case BehaviorClassification.additiveUser:
      //   return 'Heavy User';
      case BehaviorClassification.unknown:
        return 'Unknown';
    }
  }

  static BehaviorClassification fromString(String classification) {
    switch (classification.toLowerCase()) {
      case 'light user':
      case 'minimal user':
        return BehaviorClassification.lightUser;
      case 'moderate user':
        return BehaviorClassification.moderateUser;
      case 'heavy user':
        return BehaviorClassification.heavyUser;
      // case 'Heavy user':
      //   return BehaviorClassification.additiveUser;
      default:
        return BehaviorClassification.unknown;
    }
  }
}

class AIInsights {
  final double riskScore;
  final Rx<BehaviorClassification> behaviorClassification;
  final String primaryInsight;
  final List<String> recommendations;
  final String summary;
  final DateTime timestamp;
  final Map<String, dynamic>? additionalData;

  AIInsights({
    required this.riskScore,
    required this.behaviorClassification,
    required this.primaryInsight,
    required this.recommendations,
    required this.summary,
    required this.timestamp,
    this.additionalData,
  });

  Map<String, dynamic> toMap() {
    return {
      'riskScore': riskScore,
      'behaviorClassification': behaviorClassification.value.toString(),
      'primaryInsight': primaryInsight,
      'recommendations': recommendations,
      'summary': summary,
      'timestamp': timestamp.toIso8601String(),
      'additionalData': additionalData,
    };
  }

  Map<String, dynamic> toJson() => toMap();

  factory AIInsights.fromMap(Map<String, dynamic> map) {
    print(" behaviorClassification is ${BehaviorClassification.fromString(
      map['behaviorClassification'] ?? 'Unknown',
    )}");
    return AIInsights(
      riskScore: map['riskScore']?.toDouble() ?? 0.0,
      behaviorClassification: BehaviorClassification.fromString(
        map['behaviorClassification'] ?? 'Unknown',
      ).obs,
      primaryInsight: map['primaryInsight'] ?? 'No insights available',
      recommendations: List<String>.from(map['recommendations'] ?? []),
      summary: map['summary'] ?? 'No summary available',
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
      additionalData: map['additionalData'],
    );
  }

  factory AIInsights.fromJson(Map<String, dynamic> json) =>
      AIInsights.fromMap(json);

  // Create a default insights object
  factory AIInsights.defaultInsights() {
    return AIInsights(
      riskScore: 50.0,
      behaviorClassification: BehaviorClassification.moderateUser.obs,
      primaryInsight: 'Analyzing your usage patterns...',
      recommendations: ['Monitor your usage regularly'],
      summary: 'Initial analysis in progress',
      timestamp: DateTime.now(),
    );
  }

  // Create insights from daily analysis
  factory AIInsights.fromDailyAnalysis({
    required double riskScore,
    required String behaviorType,
    required List<String> insights,
    required List<String> recommendations,
  }) {
    final classification = BehaviorClassification.fromString(behaviorType);
    final primaryInsight = insights.isNotEmpty
        ? insights.first
        : 'No insights available';

    String summary;
    if (riskScore > 80) {
      summary = 'High addiction risk detected - immediate action recommended';
    } else if (riskScore > 70) {
      summary = 'Moderate addiction risk - consider preventive measures';
    } else {
      summary = 'Low addiction risk - maintain current habits';
    }

    return AIInsights(
      riskScore: riskScore,
      behaviorClassification: classification.obs,
      primaryInsight: primaryInsight,
      recommendations: recommendations,
      summary: summary,
      timestamp: DateTime.now(),
      additionalData: {'allInsights': insights, 'analysisType': 'daily'},
    );
  }

  AIInsights copyWith({
    double? riskScore,
    Rx<BehaviorClassification>? behaviorClassification,
    String? primaryInsight,
    List<String>? recommendations,
    String? summary,
    DateTime? timestamp,
    Map<String, dynamic>? additionalData,
  }) {
    return AIInsights(
      riskScore: riskScore ?? this.riskScore,
      behaviorClassification:
          behaviorClassification ?? this.behaviorClassification,
      primaryInsight: primaryInsight ?? this.primaryInsight,
      recommendations: recommendations ?? this.recommendations,
      summary: summary ?? this.summary,
      timestamp: timestamp ?? this.timestamp,
      additionalData: additionalData ?? this.additionalData,
    );
  }
}
