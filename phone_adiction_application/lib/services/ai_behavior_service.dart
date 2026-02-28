import 'dart:async';
import 'dart:math' as math;
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce/hive_ce.dart';

import '../models/usage_models.dart';
import '../features/usage_monitoring/services/usage_tracking_service.dart';
import '../models/ai_insights.dart';
import 'ai_model_integration_service.dart'; // for debugPrint if you prefer

class AIBehaviorService extends GetxService {
  final AIModelIntegrationService _aiModelService =
      Get.find<AIModelIntegrationService>();
  final UsageTrackingService _usageTrackingService =
      Get.find<UsageTrackingService>();

  // Reactive variables
  final RxString currentBehaviorPattern = 'Analyzing...'.obs;
  final RxDouble addictionRiskScore = 0.0.obs;
  final RxList<String> behaviorInsights = <String>[].obs;
  final RxList<String> recommendations = <String>[].obs;
  final RxBool isAnalyzing = false.obs;

  // Cache
  Box<Map>? _insightsCache;
  Timer? _analysisTimer;

  @override
  void onInit() {
    super.onInit();
    debugPrint('DEBUG: AIBehaviorService → onInit called');
    _initializeCache();
    _startPeriodicAnalysis();
  }

  @override
  void onClose() {
    debugPrint('DEBUG: AIBehaviorService → onClose called');
    _analysisTimer?.cancel();
    _insightsCache?.close();
    super.onClose();
  }

  Future<void> _initializeCache() async {
    debugPrint('DEBUG: _initializeCache → Starting');
    try {
      if (!Hive.isBoxOpen('ai_insights')) {
        debugPrint('DEBUG: _initializeCache → Opening Hive box');
        _insightsCache = await Hive.openBox<Map>('ai_insights');
      } else {
        _insightsCache = Hive.box<Map>('ai_insights');
        debugPrint('DEBUG: _initializeCache → Box already open');
      }
      _loadCachedInsights();
      debugPrint('DEBUG: _initializeCache → Completed successfully');
    } catch (e) {
      debugPrint('DEBUG: _initializeCache → ERROR: $e');
    }
  }

  void _loadCachedInsights() {
    debugPrint('DEBUG: _loadCachedInsights → Loading cache');
    try {
      final cached = _insightsCache?.get('latest_insights');
      if (cached != null) {
        debugPrint('DEBUG: _loadCachedInsights → Cache found');
        currentBehaviorPattern.value = cached['pattern'] ?? 'Unknown';
        addictionRiskScore.value = (cached['riskScore'] ?? 0.0).toDouble();
        behaviorInsights.value = List<String>.from(cached['insights'] ?? []);
        recommendations.value = List<String>.from(
          cached['recommendations'] ?? [],
        );
        debugPrint(
          'DEBUG: _loadCachedInsights → Loaded: ${currentBehaviorPattern.value}, risk=${addictionRiskScore.value}',
        );
      } else {
        debugPrint('DEBUG: _loadCachedInsights → No cache found');
      }
    } catch (e) {
      debugPrint('DEBUG: _loadCachedInsights → ERROR: $e');
    }
  }

  void _startPeriodicAnalysis() {
    debugPrint('DEBUG: _startPeriodicAnalysis → Starting timer (every 30 min)');
    _analysisTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      debugPrint('DEBUG: Periodic timer triggered → calling analyzeBehavior');
      analyzeBehavior();
    });

    Future.delayed(const Duration(seconds: 5), () {
      debugPrint('DEBUG: Initial delayed analysis → calling analyzeBehavior');
      analyzeBehavior();
    });
  }

  /// Main analysis method
  Future<void> analyzeBehavior([List<AppUsageInfo>? appUsageInfo]) async {
    if (isAnalyzing.value) {
      debugPrint('DEBUG: analyzeBehavior → Already analyzing, skipping');
      return;
    }

    debugPrint('DEBUG: analyzeBehavior → START');
    isAnalyzing.value = true;

    try {
      appUsageInfo ??= await _getCurrentAppUsageInfo();
      debugPrint(
        'DEBUG: analyzeBehavior → Got ${appUsageInfo.length} app usage entries',
      );

      if (appUsageInfo.isEmpty) {
        debugPrint('DEBUG: analyzeBehavior → No usage data → setting defaults');
        _setDefaultInsights();
        return;
      }

      final features = await _extractBehaviorFeatures(appUsageInfo);
      debugPrint(
        'DEBUG: analyzeBehavior → Extracted ${features.length} features: $features',
      );

      final behaviorPattern = await _aiModelService.classifyBehavior(features);
      debugPrint('DEBUG: analyzeBehavior → AI pattern: $behaviorPattern');

      final riskScore = _calculateAddictionRisk(appUsageInfo, features);
      debugPrint('DEBUG: analyzeBehavior → Calculated risk score: $riskScore');

      final insights = _generateBehaviorInsights(
        appUsageInfo,
        behaviorPattern,
        riskScore,
      );
      debugPrint(
        'DEBUG: analyzeBehavior → Generated ${insights.length} insights',
      );

      final recs = _generateRecommendations(
        behaviorPattern,
        riskScore,
        insights,
      );
      debugPrint(
        'DEBUG: analyzeBehavior → Generated ${recs.length} recommendations',
      );

      // Update UI
      currentBehaviorPattern.value = behaviorPattern;
      addictionRiskScore.value = riskScore;
      behaviorInsights.value = insights;
      recommendations.value = recs;

      await _cacheInsights({
        'pattern': behaviorPattern,
        'riskScore': riskScore,
        'insights': insights,
        'recommendations': recs,
        'timestamp': DateTime.now().toIso8601String(),
      });
      debugPrint('DEBUG: analyzeBehavior → Cached new insights');
    } catch (e, stack) {
      debugPrint('DEBUG: analyzeBehavior → ERROR: $e');
      debugPrint('DEBUG: Stack: $stack');
      _setFallbackInsights();
    } finally {
      isAnalyzing.value = false;
      debugPrint('DEBUG: analyzeBehavior → END');
    }
  }

  void _setDefaultInsights() {
    currentBehaviorPattern.value = 'Insufficient Data';
    addictionRiskScore.value = 0.0;
    behaviorInsights.value = ['Gathering usage data...'];
    recommendations.value = ['Use your device normally to generate insights'];
  }

  Future<List<AppUsageInfo>> _getCurrentAppUsageInfo() async {
    debugPrint('DEBUG: _getCurrentAppUsageInfo → START');
    try {
      final data = _usageTrackingService.appUsageList;
      debugPrint('DEBUG: _getCurrentAppUsageInfo → Got ${data.length} items');
      return data;
    } catch (e) {
      debugPrint('DEBUG: _getCurrentAppUsageInfo → ERROR: $e');
      return [];
    }
  }

  Future<Duration> _getTotalScreenTimeToday() async {
    debugPrint('DEBUG: _getTotalScreenTimeToday → START');
    try {
      final duration = _usageTrackingService.totalScreenTimeToday;
      debugPrint('DEBUG: _getTotalScreenTimeToday → Duration: $duration');
      return duration;
    } catch (e) {
      debugPrint('DEBUG: _getTotalScreenTimeToday → ERROR: $e');
      return Duration.zero;
    }
  }

  // List<double> _extractBehaviorFeatures(List<AppUsageInfo> appUsageInfo) {
  //   debugPrint(
  //     'DEBUG: _extractBehaviorFeatures → START (${appUsageInfo.length} apps)',
  //   );
  //   final totalTime = appUsageInfo.fold(
  //     0.0,
  //     (sum, data) => sum + (data.totalTimeInForeground ?? 0),
  //   );
  //   final appCount = appUsageInfo.length.toDouble();
  //   final avgSessionTime = appCount > 0 ? totalTime / appCount : 0.0;
  //
  //   final socialMediaTime = _calculateCategoryTime(appUsageInfo, [
  //     'social',
  //     'facebook',
  //     'instagram',
  //     'twitter',
  //     'tiktok',
  //   ]);
  //   final gamesTime = _calculateCategoryTime(appUsageInfo, [
  //     'game',
  //     'play',
  //     'gaming',
  //   ]);
  //   final productivityTime = _calculateCategoryTime(appUsageInfo, [
  //     'office',
  //     'email',
  //     'calendar',
  //     'notes',
  //   ]);
  //
  //   final longSessions = appUsageInfo
  //       .where((d) => (d.totalTimeInForeground ?? 0) > 3600000)
  //       .length
  //       .toDouble();
  //   final shortBursts = appUsageInfo
  //       .where((d) => (d.totalTimeInForeground ?? 0) < 300000)
  //       .length
  //       .toDouble();
  //
  //   final features = [
  //     totalTime / 3600000.0,
  //     appCount,
  //     avgSessionTime / 60000.0,
  //     totalTime > 0 ? socialMediaTime / totalTime : 0.0,
  //     totalTime > 0 ? gamesTime / totalTime : 0.0,
  //     totalTime > 0 ? productivityTime / totalTime : 0.0,
  //     longSessions,
  //     shortBursts,
  //     _getPickupFrequency(appUsageInfo),
  //     _getNightUsageRatio(appUsageInfo),
  //   ];
  //
  //   debugPrint('DEBUG: _extractBehaviorFeatures → Features: $features');
  //   return features;
  // }
  Future<List<double>> _extractBehaviorFeatures(
    List<AppUsageInfo> appUsageInfo,
  ) async {
    debugPrint(
      'DEBUG: _extractBehaviorFeatures → START (${appUsageInfo.length} apps)',
    );

    // Load expected feature names from scaler_params.json
    final scalerService = Get.find<AIModelIntegrationService>();
    if (scalerService.scalerParams == null) {
      await scalerService.loadScalerParams();
    }

    final expectedNames = List<String>.from(
      scalerService.scalerParams!['feature_names'],
    );
    debugPrint('DEBUG: Model expects ${expectedNames.length} features');

    // Create a map of computable features
    final featureMap = <String, double>{};

    // ── Core usage metrics ────────────────────────────────────────────────
    final totalTimeMs = appUsageInfo.fold<double>(
      0.0,
      (sum, d) => sum + (d.totalTimeInForeground ?? 0).toDouble(),
    );
    final totalHours = totalTimeMs / 3600000.0;
    final appCount = appUsageInfo.length.toDouble();

    debugPrint(
      'DEBUG: Total time: ${totalHours.toStringAsFixed(2)}h, Apps: ${appCount.toInt()} && ${_usageTrackingService.totalScreenTimeToday}',
    );

    // ── Improved interaction calculation ──────────────────────────────────
    var totalInteractions = 0.0;
    var totalOpenings = 0.0;

    for (var app in appUsageInfo) {
      final timeMs = (app.totalTimeInForeground ?? 0).toDouble();
      final categoryName = (app.category?.name ?? "").toLowerCase();

      // Base interactions: time-based proxy (1 interaction per minute on average)
      double baseInteractions = timeMs / 60000.0;

      // Category-specific interaction multipliers
      double interactionMultiplier = 1.0;
      if (categoryName.contains("social")) {
        interactionMultiplier =
            2.5; // High interaction (scrolling, likes, comments)
      } else if (categoryName.contains("game")) {
        interactionMultiplier =
            3.0; // Very high interaction (taps, swipes, clicks)
      } else if (categoryName.contains("productivity")) {
        interactionMultiplier = 1.5; // Moderate interaction (typing, editing)
      } else if (categoryName.contains("communication")) {
        interactionMultiplier = 2.0; // High interaction (messages, calls)
      } else if (categoryName.contains("entertainment")) {
        interactionMultiplier = 1.2; // Lower interaction (video watching)
      }

      totalInteractions += baseInteractions * interactionMultiplier;

      // Estimate app openings (rough approximation: 1 opening per 5-10 minutes of usage)
      totalOpenings += math.max(
        1.0,
        timeMs / (7 * 60000.0),
      ); // 1 per 7 minutes avg
    }

    featureMap['total_app_interactions'] = totalInteractions;
    featureMap['unique_apps'] = appCount;

    // Improved phone unlocks estimation
    final baseUnlocks = totalOpenings;
    final usageIntensity = totalHours > 0
        ? math.min(3.0, totalHours / 4.0)
        : 1.0;
    featureMap['phone_unlocks'] = baseUnlocks * usageIntensity;

    // Session duration calculations
    final avgSessionMs = appCount > 0 ? totalTimeMs / appCount : 0.0;
    featureMap['avg_lock_duration'] =
        avgSessionMs / 60000.0; // Convert to minutes

    debugPrint(
      'DEBUG: Interactions: ${totalInteractions.toStringAsFixed(0)}, Unlocks: ${featureMap['phone_unlocks']!.toStringAsFixed(0)}',
    );

    // ── Time-of-day distribution (improved logic) ──────────────────────────
    // Since we don't have per-session timestamps, use a probabilistic approach
    // based on lastTimeUsed and typical usage patterns
    double morningRatio = 0.2,
        afternoonRatio = 0.3,
        eveningRatio = 0.4,
        nightRatio = 0.1;

    // Adjust ratios based on app categories and last usage times
    double socialAppsRatio = 0.0, workAppsRatio = 0.0, gameAppsRatio = 0.0;

    for (var app in appUsageInfo) {
      final categoryName = (app.category?.name ?? "").toLowerCase();
      final timeMs = (app.totalTimeInForeground ?? 0).toDouble();
      final ratio = totalTimeMs > 0 ? timeMs / totalTimeMs : 0.0;

      if (categoryName.contains("social")) {
        socialAppsRatio += ratio;
      } else if (categoryName.contains("productivity") ||
          categoryName.contains("work")) {
        workAppsRatio += ratio;
      } else if (categoryName.contains("game")) {
        gameAppsRatio += ratio;
      }
    }

    // Adjust time distribution based on app types
    if (socialAppsRatio > 0.4) {
      // Heavy social media users tend to use more in evening/night
      eveningRatio += 0.1;
      nightRatio += 0.1;
      morningRatio -= 0.1;
      afternoonRatio -= 0.1;
    }

    if (workAppsRatio > 0.3) {
      // Work app users tend to use more during day
      morningRatio += 0.1;
      afternoonRatio += 0.2;
      eveningRatio -= 0.15;
      nightRatio -= 0.15;
    }

    if (gameAppsRatio > 0.3) {
      // Gamers tend to use more in evening/night
      eveningRatio += 0.15;
      nightRatio += 0.1;
      morningRatio -= 0.1;
      afternoonRatio -= 0.15;
    }

    // Normalize ratios to sum to 1.0
    final totalRatio =
        morningRatio + afternoonRatio + eveningRatio + nightRatio;
    if (totalRatio > 0) {
      morningRatio /= totalRatio;
      afternoonRatio /= totalRatio;
      eveningRatio /= totalRatio;
      nightRatio /= totalRatio;
    }

    final phoneUnlocks = featureMap['phone_unlocks']!;
    featureMap['morning_unlocks'] = phoneUnlocks * morningRatio;
    featureMap['afternoon_unlocks'] = phoneUnlocks * afternoonRatio;
    featureMap['evening_unlocks'] = phoneUnlocks * eveningRatio;
    featureMap['night_unlocks'] = phoneUnlocks * nightRatio;

    debugPrint(
      'DEBUG: Time distribution - M:${morningRatio.toStringAsFixed(2)} A:${afternoonRatio.toStringAsFixed(2)} E:${eveningRatio.toStringAsFixed(2)} N:${nightRatio.toStringAsFixed(2)}',
    );

    // ── Category-based calculations ──────────────────────────────────────
    final socialTimeMs = _calculateCategoryTime(appUsageInfo, "social");
    final gamesTimeMs =
        _calculateCategoryTime(appUsageInfo, "game") +
        _calculateCategoryTime(appUsageInfo, "entertainment");
    final productivityTimeMs =
        _calculateCategoryTime(appUsageInfo, "productivity") +
        _calculateCategoryTime(appUsageInfo, "work") +
        _calculateCategoryTime(appUsageInfo, "business");

    // Calculate ratios with bounds checking
    featureMap['social_media_ratio'] = totalTimeMs > 0
        ? (socialTimeMs / totalTimeMs).clamp(0.0, 1.0)
        : 0.0;
    featureMap['entertainment_ratio'] = totalTimeMs > 0
        ? (gamesTimeMs / totalTimeMs).clamp(0.0, 1.0)
        : 0.0;
    featureMap['productivity_ratio'] = totalTimeMs > 0
        ? (productivityTimeMs / totalTimeMs).clamp(0.0, 1.0)
        : 0.0;

    debugPrint(
      'DEBUG: Category ratios - Social:${featureMap['social_media_ratio']!.toStringAsFixed(2)} Games:${featureMap['entertainment_ratio']!.toStringAsFixed(2)} Work:${featureMap['productivity_ratio']!.toStringAsFixed(2)}',
    );

    // ── Derived mathematical features ────────────────────────────────────
    final interactions = featureMap['total_app_interactions']!;
    final unlocks = featureMap['phone_unlocks']!;

    featureMap['total_app_interactions_log'] = math.log(interactions + 1);
    featureMap['total_app_interactions_sqrt'] = math.sqrt(interactions);
    featureMap['total_app_interactions_squared'] = interactions * interactions;

    featureMap['phone_unlocks_log'] = math.log(unlocks + 1);
    featureMap['phone_unlocks_sqrt'] = math.sqrt(unlocks);
    featureMap['phone_unlocks_squared'] = unlocks * unlocks;

    // ── Interaction and ratio features ────────────────────────────────────
    featureMap['phone_unlocks_estimated_screen_time_interaction'] =
        unlocks * totalHours;
    featureMap['total_app_interactions_unique_apps_ratio'] = appCount > 0
        ? interactions / appCount
        : 0.0;

    // ── Physical activity placeholders (for future Health Connect integration) ──
    featureMap['physical_activity_duration'] = 0.0;
    featureMap['walking_duration'] = 0.0;
    featureMap['running_duration'] = 0.0;
    featureMap['stationary_duration'] = totalHours;
    featureMap['walking_count'] = 0.0;
    featureMap['running_count'] = 0.0;
    featureMap['stationary_count'] = 1.0;

    // ── Build final feature vector in correct order ──────────────────────
    final inputVector = <double>[];
    final missingFeatures = <String>[];

    for (final name in expectedNames) {
      final value = featureMap[name];
      if (value != null) {
        // Apply bounds checking to prevent extreme values
        final clampedValue = value.clamp(-1000.0, 1000.0);
        inputVector.add(clampedValue);
      } else {
        inputVector.add(0.0);
        missingFeatures.add(name);
      }
    }

    // Log diagnostics
    if (missingFeatures.isNotEmpty) {
      debugPrint(
        'DEBUG: Missing features (set to 0): ${missingFeatures.take(5).join(", ")}${missingFeatures.length > 5 ? "..." : ""}',
      );
    }

    debugPrint(
      'DEBUG: Built feature vector length: ${inputVector.length}/${expectedNames.length}',
    );
    debugPrint(
      'DEBUG: Key features - Interactions:${featureMap['total_app_interactions']!.toStringAsFixed(0)} Unlocks:${featureMap['phone_unlocks']!.toStringAsFixed(0)} ScreenTime:${totalHours.toStringAsFixed(1)}h',
    );

    // Validate vector for NaN/Infinity
    for (int i = 0; i < inputVector.length; i++) {
      if (!inputVector[i].isFinite) {
        debugPrint(
          'DEBUG: WARNING - Invalid value at index $i: ${inputVector[i]}',
        );
        inputVector[i] = 0.0;
      }
    }

    return inputVector;
  }

  double _calculateCategoryTime(
    List<AppUsageInfo> appUsageInfo,
    String keyword,
  ) {
    // Calculate total usage time for apps matching the keyword category
    final time = appUsageInfo
        .where((data) {
          final categoryName = (data.category?.name ?? "").toLowerCase();
          final packageName = (data.packageName ?? "").toLowerCase();
          final keyword_lower = keyword.toLowerCase();

          // Match by category name or common package name patterns
          return categoryName.contains(keyword_lower) ||
              _matchesPackagePattern(packageName, keyword_lower);
        })
        .fold(0.0, (sum, data) => sum + (data.totalTimeInForeground ?? 0));

    debugPrint(
      'DEBUG: _calculateCategoryTime → "$keyword": ${(time / 3600000.0).toStringAsFixed(2)}h',
    );
    return time;
  }

  /// Helper function to match package names to category patterns
  bool _matchesPackagePattern(String packageName, String keyword) {
    switch (keyword) {
      case 'social':
        return packageName.contains('facebook') ||
            packageName.contains('instagram') ||
            packageName.contains('twitter') ||
            packageName.contains('tiktok') ||
            packageName.contains('snapchat') ||
            packageName.contains('whatsapp') ||
            packageName.contains('telegram') ||
            packageName.contains('messenger') ||
            packageName.contains('discord') ||
            packageName.contains('reddit');

      case 'game':
        return packageName.contains('game') ||
            packageName.contains('play') ||
            packageName.contains('gaming') ||
            packageName.contains('pubg') ||
            packageName.contains('minecraft') ||
            packageName.contains('roblox') ||
            packageName.contains('candy') ||
            packageName.contains('clash');

      case 'entertainment':
        return packageName.contains('youtube') ||
            packageName.contains('netflix') ||
            packageName.contains('spotify') ||
            packageName.contains('music') ||
            packageName.contains('video') ||
            packageName.contains('media') ||
            packageName.contains('prime') ||
            packageName.contains('disney');

      case 'productivity':
      case 'work':
        return packageName.contains('office') ||
            packageName.contains('docs') ||
            packageName.contains('sheets') ||
            packageName.contains('slides') ||
            packageName.contains('email') ||
            packageName.contains('gmail') ||
            packageName.contains('calendar') ||
            packageName.contains('notes') ||
            packageName.contains('notion') ||
            packageName.contains('todoist') ||
            packageName.contains('slack');

      case 'business':
        return packageName.contains('zoom') ||
            packageName.contains('teams') ||
            packageName.contains('meet') ||
            packageName.contains('webex') ||
            packageName.contains('skype');

      default:
        return false;
    }
  }

  double _calculateAddictionRisk(
    List<AppUsageInfo> appUsageInfo,
    List<double> features,
  ) {
    debugPrint('DEBUG: _calculateAddictionRisk → START');
    double risk = 0.0;

    // Get key metrics directly from appUsageInfo since feature vector structure changed
    final totalTimeMs = appUsageInfo.fold<double>(
      0.0,
      (sum, data) => sum + (data.totalTimeInForeground ?? 0).toDouble(),
    );
    final dailyHours = totalTimeMs / 3600000.0;
    final appCount = appUsageInfo.length.toDouble();

    // Calculate category ratios
    final socialTimeMs = _calculateCategoryTime(appUsageInfo, "social");
    final socialRatio = totalTimeMs > 0 ? socialTimeMs / totalTimeMs : 0.0;

    // Calculate category ratios
    final gameTimeMs = _calculateCategoryTime(appUsageInfo, "game");
    final gameRatio = totalTimeMs > 0 ? gameTimeMs / totalTimeMs : 0.0;

    // Long sessions (apps with > 1 hour usage)
    final longSessions = appUsageInfo
        .where((d) => (d.totalTimeInForeground ?? 0) > 3600000)
        .length
        .toDouble();

    debugPrint(
      'DEBUG: Risk calculation - Hours:${dailyHours.toStringAsFixed(1)} Apps:${appCount.toInt()} Social:${socialRatio.toStringAsFixed(2)} Game:${gameRatio.toStringAsFixed(2)} LongSessions:${longSessions.toInt()}',
    );

    // Screen time risk (0-40 points)
    if (dailyHours > 12) {
      risk += 40;
    } else if (dailyHours > 10) {
      risk += 35;
    } else if (dailyHours > 8) {
      risk += 30;
    } else if (dailyHours > 6) {
      risk += 25;
    } else if (dailyHours > 4) {
      risk += 15;
    } else {
      risk += 5;
    }

    // App count risk (0-20 points)
    if (appCount > 60) {
      risk += 20;
    } else if (appCount > 50) {
      risk += 18;
    } else if (appCount > 40) {
      risk += 15;
    } else if (appCount > 30) {
      risk += 12;
    } else if (appCount > 20) {
      risk += 8;
    } else {
      risk += 3;
    }

    // Social media dependency risk (0-20 points)
    if (socialRatio > 0.6) {
      risk += 20;
    } else if (socialRatio > 0.5) {
      risk += 18;
    } else if (socialRatio > 0.4) {
      risk += 15;
    } else if (socialRatio > 0.3) {
      risk += 12;
    } else if (socialRatio > 0.2) {
      risk += 8;
    } else {
      risk += 3;
    }

    // Social media dependency risk (0-20 points)
    if (gameRatio > 0.6) {
      risk += 20;
    } else if (gameRatio > 0.5) {
      risk += 18;
    } else if (gameRatio > 0.4) {
      risk += 15;
    } else if (gameRatio > 0.3) {
      risk += 12;
    } else if (gameRatio > 0.2) {
      risk += 8;
    } else {
      risk += 3;
    }

    // Long session risk (0-20 points)
    if (longSessions > 15) {
      risk += 20;
    } else if (longSessions > 10) {
      risk += 18;
    } else if (longSessions > 8) {
      risk += 15;
    } else if (longSessions > 5) {
      risk += 12;
    } else if (longSessions > 3) {
      risk += 8;
    } else {
      risk += 2;
    }

    // Additional behavioral indicators
    final avgSessionTimeMs = appCount > 0 ? totalTimeMs / appCount : 0.0;
    final avgSessionMinutes = avgSessionTimeMs / 60000.0;

    // Very short sessions indicate compulsive checking
    final shortSessions = appUsageInfo
        .where((d) => (d.totalTimeInForeground ?? 0) < 120000) // < 2 minutes
        .length;

    if (shortSessions > 20) {
      risk += 10; // Compulsive checking behavior
    } else if (shortSessions > 15) {
      risk += 8;
    } else if (shortSessions > 10) {
      risk += 5;
    }

    // Very long average sessions
    if (avgSessionMinutes > 60) {
      risk += 10; // Binge usage patterns
    } else if (avgSessionMinutes > 45) {
      risk += 8;
    } else if (avgSessionMinutes > 30) {
      risk += 5;
    }

    final finalRisk = risk.clamp(0.0, 100.0);
    debugPrint(
      'DEBUG: _calculateAddictionRisk → Final risk: ${finalRisk.toStringAsFixed(1)} (screen:${(dailyHours > 8 ? 30 : 15).toInt()}, apps:${(appCount > 40 ? 15 : 8).toInt()}, social:${(socialRatio > 0.4 ? 15 : 8).toInt()}, sessions:${(longSessions > 8 ? 15 : 8).toInt()})',
    );
    return finalRisk;
  }

  List<String> _generateBehaviorInsights(
    List<AppUsageInfo> appUsageInfo,
    String pattern,
    double riskScore,
  ) {
    debugPrint(
      'DEBUG: _generateBehaviorInsights → pattern: $pattern, risk: $riskScore',
    );
    final insights = <String>[];

    switch (pattern) {
      case 'Heavy User':
        insights.addAll([
          'Your usage patterns indicate heavy device dependency',
          'Consider implementing strict usage boundaries',
        ]);
        break;
      case 'Moderate User':
        insights.addAll([
          'Your usage is within moderate ranges',
          'Monitor trends to maintain healthy habits',
        ]);
        break;
      case 'Light User':
        insights.addAll([
          'You maintain excellent digital wellness habits',
          'Your usage patterns are very healthy',
        ]);
        break;
      default:
        insights.add('Usage patterns are being analyzed');
    }

    if (riskScore > 70) {
      insights.add(
        'High addiction risk detected - immediate action recommended',
      );
    } else if (riskScore > 50) {
      insights.add('Moderate addiction risk - consider preventive measures');
    } else {
      insights.add('Low addiction risk - maintain current patterns');
    }

    final totalHours =
        appUsageInfo.fold(
          0.0,
          (sum, data) => sum + (data.totalTimeInForeground ?? 0),
        ) /
        3600000.0;

    if (totalHours > 8) {
      insights.add('Daily screen time exceeds recommended limits');
    }

    if (appUsageInfo.length > 40) {
      insights.add('High app switching behavior detected');
    }

    debugPrint(
      'DEBUG: _generateBehaviorInsights → Generated ${insights.length} items',
    );
    return insights;
  }

  void _setFallbackInsights() {
    currentBehaviorPattern.value = 'Analysis Unavailable';
    addictionRiskScore.value = 30.0;
    behaviorInsights.value = ['AI analysis temporarily unavailable'];
    recommendations.value = ['Monitor usage manually', 'Set personal limits'];
  }

  List<String> _generateRecommendations(
    String pattern,
    double riskScore,
    List<String> insights,
  ) {
    final recommendations = <String>[];

    // Risk-based recommendations
    if (riskScore > 80) {
      recommendations.addAll([
        'Set strict daily usage limits (max 4 hours)',
        'Enable app blocking during work/sleep hours',
        'Consider a digital detox period',
        'Seek support if needed',
      ]);
    } else if (riskScore > 60) {
      recommendations.addAll([
        'Set moderate daily usage limits (max 6 hours)',
        'Use focus modes during important tasks',
        'Schedule device-free time periods',
      ]);
    } else if (riskScore > 40) {
      recommendations.addAll([
        'Monitor usage trends regularly',
        'Set evening device curfews',
        'Use mindfulness reminders',
      ]);
    } else {
      recommendations.addAll([
        'Continue current healthy habits',
        'Regular usage monitoring',
        'Maintain work-life balance',
      ]);
    }

    // Pattern-specific recommendations
    switch (pattern) {
      case 'Heavy User':
        recommendations.add('Gradually reduce usage by 30 minutes daily');
        break;
      case 'Moderate User':
        recommendations.add('Focus on maintaining balance');
        break;
      case 'Light User':
        recommendations.add('Share your healthy habits with others');
        break;
    }

    return recommendations.take(5).toList(); // Limit to top 5
  }

  //
  Future<void> _cacheInsights(Map<String, dynamic> insights) async {
    try {
      await _insightsCache?.put('latest_insights', insights);
    } catch (e) {
      print('Error caching insights: $e');
    }
  }

  double _getPickupFrequency(List<AppUsageInfo> appUsageInfo) {
    // Simplified calculation - in reality would need more detailed data
    return appUsageInfo.length.toDouble() * 0.1;
  }

  double _getNightUsageRatio(List<AppUsageInfo> appUsageInfo) {
    // Simplified calculation - would need timestamp data
    return 0.2; // Default 20% night usage
  }

  Future<AIInsights> generateDailyInsights() async {
    final insightsList = <String>[];
    debugPrint('DEBUG: generateDailyInsights → START');

    try {
      // Get current behavior data
      //  final appUsageInfo = await _getCurrentAppUsageInfo();
      final totalTime = await _getTotalScreenTimeToday();
      // final hours = totalTime.inHours; // total full hours
      final remainingMinutes = totalTime.inMinutes % 60;
      final hoursToday =
          totalTime.inHours + (totalTime.inMinutes.remainder(60) / 60.0);

      // final totalTime = appUsageInfo.fold(
      //   0.0,
      //   (sum, data) => sum + (data.totalTimeInForeground ?? 0),
      // );
      // final hoursToday = totalTime / 3600000.0;
      // debugPrint('DEBUG: generateDailyInsights → Today hours: $hoursToday');
      debugPrint(
        'DEBUG: generateDailyInsights → Today hours: ${totalTime.inHours} and remainingMinutes ${remainingMinutes}',
      );

      // Generate insights based on today's usage
      if (hoursToday >= 8) {
        insightsList.add(
          'High screen time detected today (${hoursToday.toStringAsFixed(1)}h)',
        );
        insightsList.add('Consider taking a break every hour');
      } else if (hoursToday >= 5) {
        insightsList.add(
          'Moderate screen time today (${hoursToday.toStringAsFixed(1)}h)',
        );
        insightsList.add('Try to keep it under 6 hours');
        debugPrint('DEBUG: generateDailyInsights → END');
      } else {
        insightsList.add(
          'Great! Healthy screen time today (${hoursToday.toStringAsFixed(1)}h)',
        );
        insightsList.add('Keep up the good habits');
      }

      // Add behavior pattern insight
      insightsList.add('Usage pattern: ${currentBehaviorPattern.value}');

      // Add risk-based insight
      if (addictionRiskScore.value >= 70) {
        insightsList.add('High addiction risk - consider using focus modes');
      } else if (addictionRiskScore.value >= 40) {
        insightsList.add('Moderate risk - monitor your usage patterns');
      } else {
        insightsList.add('Low addiction risk - excellent digital wellness');
      }

      // Generate recommendations
      final recommendations = _generateSimpleRecommendations(
        addictionRiskScore.value,
      );

      // Create AIInsights from the generated data
      return AIInsights.fromDailyAnalysis(
        riskScore: addictionRiskScore.value,
        behaviorType: currentBehaviorPattern.value,
        insights: insightsList,
        recommendations: recommendations,
      );
    } catch (e) {
      debugPrint('DEBUG: generateDailyInsights → ERROR: $e');
      return AIInsights.fromDailyAnalysis(
        riskScore: 50.0,
        behaviorType: 'Analyzing',
        insights: ['Analyzing your usage patterns...'],
        recommendations: ['Keep monitoring your usage'],
      );
    }
  }

  // List<String> _generateSimpleRecommendations(double riskScore) {
  //   if (riskScore >= 80) {
  //     return [
  //       'Set strict daily usage limits',
  //       'Enable app blocking during work hours',
  //       'Take regular breaks from your device',
  //     ];
  //   } else if (riskScore >= 40) {
  //     return [
  //       'Monitor your most-used apps',
  //       'Set evening device curfews',
  //       'Use focus modes during important tasks',
  //     ];
  //   } else {
  //     return [
  //       'Maintain your current healthy usage patterns',
  //       'Continue regular usage monitoring',
  //     ];
  //   }
  // }
  List<String> _generateSimpleRecommendations(double riskScore) {
    if (riskScore >= 90) {
      return [
        'Immediately reduce daily screen time by at least 40%',
        'Enable full app blocking for social media and gaming apps',
        'Activate strict focus mode during work/study hours',
        'Schedule mandatory device-free periods (2–3 hours daily)',
        'Review your digital wellbeing score weekly',
      ];
    } else if (riskScore >= 75) {
      return [
        'Set strict daily usage limits',
        'Enable app blocking during work or school hours',
        'Disable non-essential notifications',
        'Avoid device usage 1 hour before sleep',
        'Track your screen time every evening',
      ];
    } else if (riskScore >= 60) {
      return [
        'Reduce social media usage by 25%',
        'Use focus mode during important tasks',
        'Set app time limits for high-usage apps',
        'Take a 10-minute break every hour of usage',
      ];
    } else if (riskScore >= 40) {
      return [
        'Monitor your most-used apps',
        'Set evening device curfews',
        'Avoid multitasking with entertainment apps',
        'Review your daily usage summary',
      ];
    } else if (riskScore >= 20) {
      return [
        'Maintain your current healthy usage patterns',
        'Continue regular usage monitoring',
        'Schedule occasional digital detox hours',
      ];
    } else {
      return [
        'Excellent digital balance!',
        'Keep maintaining your healthy screen habits',
        'Use your device intentionally and mindfully',
      ];
    }
  }
}

// import 'dart:async';
// import 'package:get/get.dart';
// import 'package:hive_ce_flutter/hive_flutter.dart';
// import 'package:phone_adiction_application/features/usage_monitoring/services/usage_tracking_service.dart';
//
// import '../features/usage_monitoring/models/usage_models.dart';
// import '../models/ai_insights.dart';
// import './ai_model_integration_service.dart';
//
// class AIBehaviorService extends GetxService {
//   final AIModelIntegrationService _aiModelService =
//       Get.find<AIModelIntegrationService>();
//
//   final UsageTrackingService _usageTrackingService =
//       Get.find<UsageTrackingService>();
//
//   // Reactive variables for AI insights
//   final RxString currentBehaviorPattern = 'Analyzing...'.obs;
//   final RxDouble addictionRiskScore = 0.0.obs;
//   final RxList<String> behaviorInsights = <String>[].obs;
//   final RxList<String> recommendations = <String>[].obs;
//   final RxBool isAnalyzing = false.obs;
//
//   // Cache for AI insights
//   Box<Map>? _insightsCache;
//   Timer? _analysisTimer;
//
//   @override
//   void onInit() {
//     super.onInit();
//     _initializeCache();
//     _startPeriodicAnalysis();
//   }
//
//   @override
//   void onClose() {
//     _analysisTimer?.cancel();
//     _insightsCache?.close();
//     super.onClose();
//   }
//
//   Future<void> _initializeCache() async {
//     try {
//       if (!Hive.isBoxOpen('ai_insights')) {
//         _insightsCache = await Hive.openBox<Map>('ai_insights');
//       } else {
//         _insightsCache = Hive.box<Map>('ai_insights');
//       }
//       _loadCachedInsights();
//     } catch (e) {
//       print('Error initializing AI insights cache: $e');
//     }
//   }
//
//   void _loadCachedInsights() {
//     try {
//       final cached = _insightsCache?.get('latest_insights');
//       if (cached != null) {
//         currentBehaviorPattern.value = cached['pattern'] ?? 'Unknown';
//         addictionRiskScore.value = (cached['riskScore'] ?? 0.0).toDouble();
//         behaviorInsights.value = List<String>.from(cached['insights'] ?? []);
//         recommendations.value = List<String>.from(
//           cached['recommendations'] ?? [],
//         );
//       }
//     } catch (e) {
//       print('Error loading cached insights: $e');
//     }
//   }
//
//   void _startPeriodicAnalysis() {
//     // Analyze behavior every 30 minutes
//     _analysisTimer = Timer.periodic(const Duration(minutes: 30), (timer) {
//       analyzeBehavior();
//     });
//
//     // Initial analysis
//     Future.delayed(const Duration(seconds: 5), () => analyzeBehavior());
//   }
//
//   /// Main method to analyze user behavior using AI models
//   Future<void> analyzeBehavior([List<AppUsageInfo>? appUsageInfo]) async {
//     if (isAnalyzing.value) return;
//
//     isAnalyzing.value = true;
//
//     try {
//       // Get usage data if not provided
//       appUsageInfo ??= await _getCurrentAppUsageInfo();
//
//       if (appUsageInfo.isEmpty) {
//         _setDefaultInsights();
//         return;
//       }
//
//       // Extract features for AI analysis
//       final features = _extractBehaviorFeatures(appUsageInfo);
//
//       // Get AI classification
//       final behaviorPattern = await _aiModelService.classifyBehavior(features);
//
//       // Calculate risk score
//       final riskScore = _calculateAddictionRisk(appUsageInfo, features);
//
//       // Generate insights
//       final insights = _generateBehaviorInsights(
//         appUsageInfo,
//         behaviorPattern,
//         riskScore,
//       );
//
//       // Generate recommendations
//       final recs = _generateRecommendations(
//         behaviorPattern,
//         riskScore,
//         insights,
//       );
//
//       // Update reactive variables
//       currentBehaviorPattern.value = behaviorPattern;
//       addictionRiskScore.value = riskScore;
//       behaviorInsights.value = insights;
//       recommendations.value = recs;
//
//       // Cache the results
//       await _cacheInsights({
//         'pattern': behaviorPattern,
//         'riskScore': riskScore,
//         'insights': insights,
//         'recommendations': recs,
//         'timestamp': DateTime.now().toIso8601String(),
//       });
//     } catch (e) {
//       print('Error analyzing behavior: $e');
//       _setFallbackInsights();
//     } finally {
//       isAnalyzing.value = false;
//     }
//   }
//
//   Future<List<AppUsageInfo>> _getCurrentAppUsageInfo() async {
//     try {
//       // This would typically come from your usage tracking service
//       // For now, return sample data or integrate with your existing usage controller
//       return _usageTrackingService.appUsageList;
//     } catch (e) {
//       print('Error getting usage data: $e');
//       return [];
//     }
//   }
//
//   Future<Duration> _getTotalScreenTimeToday() async {
//     try {
//       // This would typically come from your usage tracking service
//       // For now, return sample data or integrate with your existing usage controller
//       return _usageTrackingService.totalScreenTimeToday;
//     } catch (e) {
//       print('Error getting usage data: $e');
//       return Duration();
//     }
//   }
//
//   List<double> _extractBehaviorFeatures(List<AppUsageInfo> appUsageInfo) {
//     final totalTime = appUsageInfo.fold(
//       0.0,
//       (sum, data) => sum + (data.totalTimeInForeground ?? 0),
//     );
//
//     final appCount = appUsageInfo.length;
//     final avgSessionTime = appCount > 0 ? totalTime / appCount : 0.0;
//
//     // Calculate time distribution
//     final socialMediaTime = _calculateCategoryTime(appUsageInfo, [
//       'social',
//       'facebook',
//       'instagram',
//       'twitter',
//       'tiktok',
//     ]);
//     final gamesTime = _calculateCategoryTime(appUsageInfo, [
//       'game',
//       'play',
//       'gaming',
//     ]);
//     final productivityTime = _calculateCategoryTime(appUsageInfo, [
//       'office',
//       'email',
//       'calendar',
//       'notes',
//     ]);
//
//     // Calculate session patterns
//     final longSessions = appUsageInfo
//         .where((d) => (d.totalTimeInForeground ?? 0) > 3600000)
//         .length; // > 1 hour
//     final shortBursts = appUsageInfo
//         .where((d) => (d.totalTimeInForeground ?? 0) < 300000)
//         .length; // < 5 min
//
//     return [
//       totalTime / 3600000.0, // Total hours
//       appCount.toDouble(),
//       avgSessionTime / 60000.0, // Average session in minutes
//       socialMediaTime / totalTime, // Social media ratio
//       gamesTime / totalTime, // Games ratio
//       productivityTime / totalTime, // Productivity ratio
//       longSessions.toDouble(),
//       shortBursts.toDouble(),
//       _getPickupFrequency(appUsageInfo),
//       _getNightUsageRatio(appUsageInfo),
//     ];
//   }
//
//   double _calculateCategoryTime(
//     List<AppUsageInfo> appUsageInfo,
//     List<String> keywords,
//   ) {
//     return appUsageInfo
//         .where(
//           (data) => keywords.any(
//             (keyword) =>
//                 (data.packageName ?? "").toLowerCase().contains(keyword),
//             //   || (data.appName?.toLowerCase().contains(keyword) ?? false),
//           ),
//         )
//         .fold(0.0, (sum, data) => sum + (data.totalTimeInForeground ?? 0));
//   }
//
//   double _getPickupFrequency(List<AppUsageInfo> appUsageInfo) {
//     // Simplified calculation - in reality would need more detailed data
//     return appUsageInfo.length.toDouble() * 0.1;
//   }
//
//   double _getNightUsageRatio(List<AppUsageInfo> appUsageInfo) {
//     // Simplified calculation - would need timestamp data
//     return 0.2; // Default 20% night usage
//   }
//
//   double _calculateAddictionRisk(
//     List<AppUsageInfo> appUsageInfo,
//     List<double> features,
//   ) {
//     double risk = 0.0;
//
//     // Screen time factor (0-40 points)
//     final dailyHours = features[0];
//     if (dailyHours > 10) {
//       risk += 40;
//     } else if (dailyHours > 8) {
//       risk += 35;
//     } else if (dailyHours > 6) {
//       risk += 25;
//     } else if (dailyHours > 4) {
//       risk += 15;
//     } else {
//       risk += 5;
//     }
//
//     // App diversity factor (0-20 points)
//     final appCount = features[1];
//     if (appCount > 50) {
//       risk += 20;
//     } else if (appCount > 30) {
//       risk += 15;
//     } else if (appCount > 20) {
//       risk += 10;
//     } else {
//       risk += 5;
//     }
//     // Social media dependency (0-20 points)
//     final socialRatio = features[3];
//     if (socialRatio > 0.5) {
//       risk += 20;
//     } else if (socialRatio > 0.3)
//       risk += 15;
//     else if (socialRatio > 0.2)
//       risk += 10;
//     else
//       risk += 5;
//
//     // Session length patterns (0-20 points)
//     final longSessions = features[6];
//     if (longSessions > 10) {
//       risk += 20;
//     } else if (longSessions > 5)
//       risk += 15;
//     else if (longSessions > 3)
//       risk += 10;
//     else
//       risk += 5;
//
//     return risk.clamp(0.0, 100.0);
//   }
//
//   List<String> _generateBehaviorInsights(
//     List<AppUsageInfo> appUsageInfo,
//     String pattern,
//     double riskScore,
//   ) {
//     final insights = <String>[];
//
//     // Pattern-based insights
//     switch (pattern) {
//       case 'Heavy User':
//         insights.add('Your usage patterns indicate heavy device dependency');
//         insights.add('Consider implementing strict usage boundaries');
//         break;
//       case 'Moderate User':
//         insights.add('Your usage is within moderate ranges');
//         insights.add('Monitor trends to maintain healthy habits');
//         break;
//       case 'Light User':
//         insights.add('You maintain excellent digital wellness habits');
//         insights.add('Your usage patterns are very healthy');
//         break;
//       default:
//         insights.add('Usage patterns are being analyzed');
//     }
//
//     // Risk-based insights
//     if (riskScore > 70) {
//       insights.add(
//         'High addiction risk detected - immediate action recommended',
//       );
//     } else if (riskScore > 50) {
//       insights.add('Moderate addiction risk - consider preventive measures');
//     } else {
//       insights.add('Low addiction risk - maintain current patterns');
//     }
//
//     // Usage-specific insights
//     final totalHours =
//         appUsageInfo.fold(
//           0.0,
//           (sum, data) => sum + (data.totalTimeInForeground ?? 0),
//         ) /
//         3600000.0;
//     if (totalHours > 8) {
//       insights.add('Daily screen time exceeds recommended limits');
//     }
//
//     if (appUsageInfo.length > 40) {
//       insights.add('High app switching behavior detected');
//     }
//
//     return insights;
//   }
//
//   List<String> _generateRecommendations(
//     String pattern,
//     double riskScore,
//     List<String> insights,
//   ) {
//     final recommendations = <String>[];
//
//     // Risk-based recommendations
//     if (riskScore > 80) {
//       recommendations.addAll([
//         'Set strict daily usage limits (max 4 hours)',
//         'Enable app blocking during work/sleep hours',
//         'Consider a digital detox period',
//         'Seek support if needed',
//       ]);
//     } else if (riskScore > 60) {
//       recommendations.addAll([
//         'Set moderate daily usage limits (max 6 hours)',
//         'Use focus modes during important tasks',
//         'Schedule device-free time periods',
//       ]);
//     } else if (riskScore > 40) {
//       recommendations.addAll([
//         'Monitor usage trends regularly',
//         'Set evening device curfews',
//         'Use mindfulness reminders',
//       ]);
//     } else {
//       recommendations.addAll([
//         'Continue current healthy habits',
//         'Regular usage monitoring',
//         'Maintain work-life balance',
//       ]);
//     }
//
//     // Pattern-specific recommendations
//     switch (pattern) {
//       case 'Heavy User':
//         recommendations.add('Gradually reduce usage by 30 minutes daily');
//         break;
//       case 'Moderate User':
//         recommendations.add('Focus on maintaining balance');
//         break;
//       case 'Light User':
//         recommendations.add('Share your healthy habits with others');
//         break;
//     }
//
//     return recommendations.take(5).toList(); // Limit to top 5
//   }
//
//   Future<void> _cacheInsights(Map<String, dynamic> insights) async {
//     try {
//       await _insightsCache?.put('latest_insights', insights);
//     } catch (e) {
//       print('Error caching insights: $e');
//     }
//   }
//
//   void _setDefaultInsights() {
//     currentBehaviorPattern.value = 'Insufficient Data';
//     addictionRiskScore.value = 0.0;
//     behaviorInsights.value = ['Gathering usage data...'];
//     recommendations.value = ['Use your device normally to generate insights'];
//   }
//
//   void _setFallbackInsights() {
//     currentBehaviorPattern.value = 'Analysis Unavailable';
//     addictionRiskScore.value = 30.0;
//     behaviorInsights.value = ['AI analysis temporarily unavailable'];
//     recommendations.value = ['Monitor usage manually', 'Set personal limits'];
//   }
//
//   /// Get behavior trend over time
//   List<double> getBehaviorTrend(int days) {
//     // This would return historical risk scores
//     // For now, return sample trend data
//     return List.generate(
//       days,
//       (index) =>
//           addictionRiskScore.value +
//           (index - days / 2) * 2 +
//           (days - index) * 0.5,
//     );
//   }
//
//   /// Get category-wise usage breakdown
//   Map<String, double> getCategoryBreakdown() {
//     return {
//       'Social Media': 0.3,
//       'Entertainment': 0.25,
//       'Productivity': 0.2,
//       'Games': 0.15,
//       'Others': 0.1,
//     };
//   }
//
//   /// Force refresh analysis
//   Future<void> refreshAnalysis() async {
//     await analyzeBehavior();
//   }
//
//   /// Generate daily insights for dashboard
//   Future<AIInsights> generateDailyInsights() async {
//     final insightsList = <String>[];
//
//     try {
//       // Get current behavior data
//       final appUsageInfo = await _getCurrentAppUsageInfo();
//       //final totalTime = await _getTotalScreenTimeToday();
//       final totalTime = appUsageInfo.fold(
//         0.0,
//         (sum, data) => sum + (data.totalTimeInForeground ?? 0),
//       );
//       final hoursToday = totalTime / 3600000.0;
//
//       // Generate insights based on today's usage
//       if (hoursToday > 8) {
//         insightsList.add(
//           'High screen time detected today (${hoursToday.toStringAsFixed(1)}h)',
//         );
//         insightsList.add('Consider taking a break every hour');
//       } else if (hoursToday > 6) {
//         insightsList.add(
//           'Moderate screen time today (${hoursToday.toStringAsFixed(1)}h)',
//         );
//         insightsList.add('Try to keep it under 6 hours');
//       } else {
//         insightsList.add(
//           'Great! Healthy screen time today (${hoursToday.toStringAsFixed(1)}h)',
//         );
//         insightsList.add('Keep up the good habits');
//       }
//
//       // Add behavior pattern insight
//       insightsList.add('Usage pattern: ${currentBehaviorPattern.value}');
//
//       // Add risk-based insight
//       if (addictionRiskScore.value > 70) {
//         insightsList.add('High addiction risk - consider using focus modes');
//       } else if (addictionRiskScore.value > 50) {
//         insightsList.add('Moderate risk - monitor your usage patterns');
//       } else {
//         insightsList.add('Low addiction risk - excellent digital wellness');
//       }
//
//       // Generate recommendations
//       final recommendations = _generateSimpleRecommendations(
//         addictionRiskScore.value,
//       );
//
//       // Create AIInsights from the generated data
//       return AIInsights.fromDailyAnalysis(
//         riskScore: addictionRiskScore.value,
//         behaviorType: currentBehaviorPattern.value,
//         insights: insightsList,
//         recommendations: recommendations,
//       );
//     } catch (e) {
//       return AIInsights.fromDailyAnalysis(
//         riskScore: 50.0,
//         behaviorType: 'Analyzing',
//         insights: ['Analyzing your usage patterns...'],
//         recommendations: ['Keep monitoring your usage'],
//       );
//     }
//   }
//
//   /// Helper method to generate simple recommendations
//   List<String> _generateSimpleRecommendations(double riskScore) {
//     if (riskScore > 80) {
//       return [
//         'Set strict daily usage limits',
//         'Enable app blocking during work hours',
//         'Take regular breaks from your device',
//       ];
//     } else if (riskScore > 60) {
//       return [
//         'Monitor your most-used apps',
//         'Set evening device curfews',
//         'Use focus modes during important tasks',
//       ];
//     } else {
//       return [
//         'Maintain your current healthy usage patterns',
//         'Continue regular usage monitoring',
//       ];
//     }
//   }
//
//   /// Get weekly usage trends
//   Future<List<double>> getWeeklyTrends() async {
//     try {
//       // This would typically fetch historical data
//       // For now, generate sample trend data
//       final currentRisk = addictionRiskScore.value;
//       return List.generate(7, (index) {
//         // Simulate weekly variation
//         final variation = (index - 3) * 5 + (index % 2 == 0 ? 3 : -3);
//         return (currentRisk + variation).clamp(0.0, 100.0);
//       });
//     } catch (e) {
//       return List.generate(7, (index) => 50.0);
//     }
//   }
//
//   /// Get app category insights
//   Future<Map<String, Map<String, double>>> getAppCategoryInsights() async {
//     try {
//       final appUsageInfo = await _getCurrentAppUsageInfo();
//       final totalTime = appUsageInfo.fold(
//         0.0,
//         (sum, data) => sum + (data.totalTimeInForeground ?? 0),
//       );
//
//       if (totalTime == 0) {
//         return {
//           'Social Media': {'time': 0.0, 'percentage': 0.0},
//           'Entertainment': {'time': 0.0, 'percentage': 0.0},
//           'Productivity': {'time': 0.0, 'percentage': 0.0},
//           'Games': {'time': 0.0, 'percentage': 0.0},
//           'Others': {'time': 0.0, 'percentage': 0.0},
//         };
//       }
//
//       final socialTime = _calculateCategoryTime(appUsageInfo, [
//         'social',
//         'facebook',
//         'instagram',
//         'twitter',
//         'tiktok',
//         'snapchat',
//       ]);
//       final entertainmentTime = _calculateCategoryTime(appUsageInfo, [
//         'youtube',
//         'netflix',
//         'music',
//         'video',
//         'media',
//       ]);
//       final gamesTime = _calculateCategoryTime(appUsageInfo, [
//         'game',
//         'play',
//         'gaming',
//       ]);
//       final productivityTime = _calculateCategoryTime(appUsageInfo, [
//         'office',
//         'email',
//         'calendar',
//         'notes',
//         'work',
//       ]);
//       final othersTime =
//           totalTime -
//           socialTime -
//           entertainmentTime -
//           gamesTime -
//           productivityTime;
//
//       return {
//         'Social Media': {
//           'time': socialTime / 3600000.0, // Convert to hours
//           'percentage': (socialTime / totalTime) * 100,
//         },
//         'Entertainment': {
//           'time': entertainmentTime / 3600000.0,
//           'percentage': (entertainmentTime / totalTime) * 100,
//         },
//         'Games': {
//           'time': gamesTime / 3600000.0,
//           'percentage': (gamesTime / totalTime) * 100,
//         },
//         'Productivity': {
//           'time': productivityTime / 3600000.0,
//           'percentage': (productivityTime / totalTime) * 100,
//         },
//         'Others': {
//           'time': othersTime / 3600000.0,
//           'percentage': (othersTime / totalTime) * 100,
//         },
//       };
//     } catch (e) {
//       print('Error getting app category insights: $e');
//       return {
//         'Social Media': {'time': 2.5, 'percentage': 30.0},
//         'Entertainment': {'time': 2.0, 'percentage': 25.0},
//         'Productivity': {'time': 1.5, 'percentage': 20.0},
//         'Games': {'time': 1.0, 'percentage': 15.0},
//         'Others': {'time': 1.0, 'percentage': 10.0},
//       };
//     }
//   }
// }
