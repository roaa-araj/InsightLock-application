// import 'dart:convert';
// import 'dart:math';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:phone_adiction_application/models/usage_models.dart';
// import 'package:phone_adiction_application/models/ai_insights.dart';
// import './ai_model_integration_service.dart';
//
// class AIInsightsService extends GetxService {
//   final AIModelIntegrationService _aiModelService =
//       Get.find<AIModelIntegrationService>();
//
//   static const String _modelsBasePath = 'models/';
//
//   // TensorFlow Lite model path
//   static const String _tfliteModelPath = 'models/ai_model.tflite';
//
//   @override
//   void onInit() {
//     super.onInit();
//     _verifyModelAvailability();
//   }
//
//   Future<void> _verifyModelAvailability() async {
//     print('🔍 Checking TensorFlow Lite model...');
//
//     try {
//       final bytes = await rootBundle.load(_tfliteModelPath);
//       print('   ✓ TensorFlow Lite model found (${bytes.lengthInBytes} bytes)');
//     } catch (e) {
//       print('   ✗ TensorFlow Lite model NOT available → $e');
//     }
//   }
//
//   /// Generate comprehensive AI insights from usage data
//   Future<AIInsights> generateInsights(List<AppUsageInfo> appUsageInfo) async {
//     try {
//       // Extract features for ML analysis
//       final features = _extractFeatures(appUsageInfo);
//
//       // Get clustering results from multiple models
//       final clusteringResults = await _performClustering(features);
//
//       // Generate behavioral patterns
//       final patterns = await _analyzeBehavioralPatterns(appUsageInfo, features);
//
//       // Generate risk assessment
//       final riskScore = _calculateRiskScore(appUsageInfo, clusteringResults);
//
//       // Generate actionable recommendations
//       final recommendations = _generateRecommendations(
//         patterns,
//         riskScore,
//         clusteringResults,
//       );
//
//       // Convert patterns to insights list for the new format
//       final insightsList = patterns;
//
//       // Get behavior classification from clustering results
//       final behaviorType = clusteringResults['primary_cluster'] ?? 'Unknown';
//
//       // Create AIInsights using the new factory method
//       return AIInsights.fromDailyAnalysis(
//         riskScore: riskScore,
//         behaviorType: behaviorType,
//         insights: insightsList,
//         recommendations: recommendations,
//       );
//     } catch (e) {
//       print('Error generating AI insights: $e');
//       return _getFallbackInsights(appUsageInfo);
//     }
//   }
//
//   List<double> _extractFeatures(List<AppUsageInfo> appUsageInfo) {
//     if (appUsageInfo.isEmpty) return List.filled(10, 0.0);
//
//     // Calculate various usage metrics
//     final totalScreenTime = appUsageInfo.fold(
//       0.0,
//       (sum, data) => sum + (data.totalTimeInForeground ?? 0),
//     );
//     final appCount = appUsageInfo.length;
//     final avgSessionLength = totalScreenTime / max(1, appCount);
//
//     // Time-based features
//     final morningUsage = _getTimeBasedUsage(appUsageInfo, 6, 12);
//     final afternoonUsage = _getTimeBasedUsage(appUsageInfo, 12, 18);
//     final eveningUsage = _getTimeBasedUsage(appUsageInfo, 18, 24);
//     final nightUsage = _getTimeBasedUsage(appUsageInfo, 0, 6);
//
//     // App category distribution
//     final socialMediaTime = _getCategoryUsage(appUsageInfo, [
//       'social',
//       'communication',
//     ]);
//     final entertainmentTime = _getCategoryUsage(appUsageInfo, [
//       'entertainment',
//       'games',
//     ]);
//     final productivityTime = _getCategoryUsage(appUsageInfo, [
//       'productivity',
//       'business',
//     ]);
//
//     return [
//       totalScreenTime / 3600000.0, // Convert to hours
//       appCount.toDouble(),
//       avgSessionLength / 60000.0, // Convert to minutes
//       morningUsage,
//       afternoonUsage,
//       eveningUsage,
//       nightUsage,
//       socialMediaTime,
//       entertainmentTime,
//       productivityTime,
//     ];
//   }
//
//   double _getTimeBasedUsage(
//     List<AppUsageInfo> appUsageInfo,
//     int startHour,
//     int endHour,
//   ) {
//     // This is a simplified version - in reality you'd need more granular timestamp data
//     return appUsageInfo.fold(
//           0.0,
//           (sum, data) => sum + (data.totalTimeInForeground ?? 0),
//         ) /
//         4.0;
//   }
//
//   double _getCategoryUsage(
//     List<AppUsageInfo> appUsageInfo,
//     List<String> categories,
//   ) {
//     // Simplified category matching based on app names
//     return appUsageInfo
//         .where(
//           (data) => categories.any(
//             (cat) => (data.packageName ?? "").toLowerCase().contains(cat),
//             //  ||
//             // (data.appName?.toLowerCase().contains(cat) ?? false)
//           ),
//         )
//         .fold(0.0, (sum, data) => sum + (data.totalTimeInForeground ?? 0));
//   }
//
//   Future<Map<String, dynamic>> _performClustering(List<double> features) async {
//     try {
//       // Use TensorFlow Lite K-means model for clustering
//       final results = <String, dynamic>{};
//
//       // KMeans clustering using TensorFlow Lite
//       final kmeansResult = await _aiModelService.classifyBehavior(features);
//       results['kmeans_cluster'] = kmeansResult;
//       results['primary_cluster'] = kmeansResult;
//
//       // For now, we'll use the same result for other clustering methods
//       // In a production app, you might have separate TFLite models for each
//       results['dbscan_cluster'] = kmeansResult;
//       results['gmm_cluster'] = kmeansResult;
//       results['hierarchical_cluster'] = kmeansResult;
//
//       return results;
//     } catch (e) {
//       print('TensorFlow Lite clustering failed: $e');
//       return {'primary_cluster': 'Moderate User'};
//     }
//   }
//
//   // Removed - no longer needed with TensorFlow Lite approach
//
//   Future<List<String>> _analyzeBehavioralPatterns(
//     List<AppUsageInfo> appUsageInfo,
//     List<double> features,
//   ) async {
//     final patterns = <String>[];
//
//     // Identify usage intensity patterns
//     if (features[0] > 8.0) {
//       // More than 8 hours daily
//       patterns.add('Spending excessive time on mobile device');
//     } else if (features[0] > 4.0) {
//       patterns.add('Balanced mobile device usage');
//     }
//
//     // Identify app switching patterns
//     if (features[1] > 50) {
//       // More than 50 apps used
//       patterns.add('Frequent switching between applications');
//     }
//
//     // Identify time-based patterns
//     final totalDaytime = features[3] + features[4]; // Morning + afternoon
//     final totalNighttime = features[5] + features[6]; // Evening + night
//
//     if (totalNighttime > totalDaytime * 1.5) {
//       patterns.add('Predominantly using device during evening/night hours');
//     }
//
//     // Identify social media dependency
//     if (features[7] > features[0] * 0.4) {
//       // Social media > 40% of total time
//       patterns.add('High reliance on social media applications');
//     }
//
//     return patterns;
//   }
//
//   double _calculateRiskScore(
//     List<AppUsageInfo> appUsageInfo,
//     Map<String, dynamic> clusteringResults,
//   ) {
//     double score = 0.0;
//
//     // Base score from clustering
//     final cluster = clusteringResults['primary_cluster'] ?? 'Unknown';
//     switch (cluster) {
//       case 'Light User':
//         score += 0.2;
//         break;
//       case 'Moderate User':
//         score += 0.4;
//         break;
//       case 'Heavy User':
//         score += 0.7;
//         break;
//       case 'Addictive User':
//         score += 0.9;
//         break;
//       default:
//         score += 0.5;
//     }
//
//     // Adjust based on usage patterns
//     final totalTime = appUsageInfo.fold(
//       0.0,
//       (sum, data) => sum + (data.totalTimeInForeground ?? 0),
//     );
//     final hoursPerDay = totalTime / (1000 * 60 * 60); // Convert to hours
//
//     if (hoursPerDay > 10) {
//       score += 0.2;
//     } else if (hoursPerDay > 6) {
//       score += 0.1;
//     }
//
//     // Adjust based on app count
//     if (appUsageInfo.length > 100) score += 0.1;
//
//     return (score * 100).clamp(0.0, 100.0);
//   }
//
//   List<String> _generateRecommendations(
//     List<String> patterns,
//     double riskScore,
//     Map<String, dynamic> clusteringResults,
//   ) {
//     final recommendations = <String>[];
//
//     // Risk-based recommendations
//     if (riskScore >= 80) {
//       recommendations.add('Consider setting strict daily usage limits');
//       recommendations.add('Enable app blocking during work hours');
//       recommendations.add('Take regular breaks from your device');
//     } else if (riskScore >= 60) {
//       recommendations.add('Monitor your most-used apps');
//       recommendations.add('Set evening device curfews');
//       recommendations.add('Use focus modes during important tasks');
//     } else {
//       recommendations.add('Maintain your current healthy usage patterns');
//       recommendations.add('Consider mindful usage tracking');
//     }
//
//     // Pattern-based recommendations
//     for (final pattern in patterns) {
//       if (pattern.contains('night') || pattern.contains('evening')) {
//         recommendations.add('Avoid device usage 1 hour before bedtime');
//         recommendations.add('Enable night mode or blue light filters');
//       } else if (pattern.contains('social media')) {
//         recommendations.add('Set time limits for social media apps');
//         recommendations.add('Try social media detox periods');
//       } else if (pattern.contains('switching') ||
//           pattern.contains('frequent')) {
//         recommendations.add('Focus on single-tasking');
//         recommendations.add('Organize apps to reduce distractions');
//       }
//     }
//
//     return recommendations.take(5).toList(); // Limit to 5 recommendations
//   }
// }
//
// AIInsights _getFallbackInsights(List<AppUsageInfo> appUsageInfo) {
//   final totalTime = appUsageInfo.fold(
//     0.0,
//     (sum, data) => sum + (data.totalTimeInForeground ?? 0),
//   );
//   final hoursPerDay = totalTime / (1000 * 60 * 60);
//
//   double riskScore = 30.0;
//   if (hoursPerDay > 8) {
//     riskScore = 80.0;
//   } else if (hoursPerDay > 6) {
//     riskScore = 60.0;
//   } else if (hoursPerDay > 4) {
//     riskScore = 45.0;
//   }
//
//   return AIInsights.fromDailyAnalysis(
//     riskScore: riskScore,
//     behaviorType: hoursPerDay >= 6 ? 'Heavy User' : 'Moderate User',
//     insights: [
//       'Based on screen time patterns',
//       'Basic analysis completed (AI models unavailable)',
//     ],
//     recommendations: [
//       'Monitor your usage regularly',
//       'Set daily time limits',
//       'Take breaks every hour',
//     ],
//   );
// }
