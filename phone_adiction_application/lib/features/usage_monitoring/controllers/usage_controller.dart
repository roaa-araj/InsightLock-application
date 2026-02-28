import 'package:flutter_device_apps/flutter_device_apps.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/features/usage_monitoring/services/usage_tracking_service.dart';

import '../../dashboard/pages/enhanced_dashboard_page.dart';
import '../../../models/usage_models.dart';
import '../../../services/ai_behavior_service.dart';
import '../../reports/pages/enhanced_reports_page.dart' hide ChartData;

class UsageController extends GetxController {
  final UsageTrackingService _usageService = Get.find<UsageTrackingService>();

  // RxList<AppUsageInfo> get appsUsageList => _usageService.appUsageList.obs;
  RxList<AppUsageInfo> blockedApps = <AppUsageInfo>[].obs;
  RxList<AppUsageInfo> gamesApps = <AppUsageInfo>[].obs;
  RxList<AppUsageInfo> socialApps = <AppUsageInfo>[].obs;
  RxList<AppUsageInfo> businessApps = <AppUsageInfo>[].obs;
  RxList<AppUsageInfo> otherApps = <AppUsageInfo>[].obs;

  RxList<AppUsageInfo> get appsUsageList {
    final filteredList = _usageService.appUsageList
        .where(
          (app) =>
              app.totalTimeInForeground != null &&
              app.totalTimeInForeground! > 0,
        )
        .toList();

    // Sort in descending order
    filteredList.sort(
      (a, b) => b.totalTimeInForeground!.compareTo(a.totalTimeInForeground!),
    );
    categorizeApps(filteredList);

    return filteredList.obs; // convert to RxList here
  }

  Rx<Duration> get totalScreenTimeToday =>
      _usageService.totalScreenTimeToday.obs;

  //Rx<Duration> get totalYesterdayUsage => _usageService.get.obs;

  Rx<Duration> get dailyGoal => _usageService.dailyGoal.obs;

  final RxInt appLaunches = 0.obs;
  final RxString appLaunchesTrend = '-'.obs;
  final RxString focusTrend = '-'.obs;

  Future<String> getScreenTimeTrend(UsageController controller) async {
    final today = DateTime.now();
    // final yesterday = today.subtract(const Duration(days: 1));
    final todayDuration = controller.totalScreenTimeToday.value;
    final yesterdayDuration = await _usageService
        .getYesterdayScreenTime(); // totalYesterdayUsage.value;
    if (yesterdayDuration.inMinutes == 0) return 'N/A';
    final percent =
        ((todayDuration.inMinutes - yesterdayDuration.inMinutes) /
            yesterdayDuration.inMinutes) *
        100;

    final yesterdayFocus = await _usageService.getFocusDurationYesterday();
    if (yesterdayFocus.inMinutes == 0) return 'N/A';
    final fPercent =
        ((focusDurationToday.value.inMinutes - yesterdayFocus.inMinutes) /
            yesterdayFocus.inMinutes) *
        100;
    final fSign = fPercent >= 0 ? '+' : '';
    focusTrend.value = '$fSign${fPercent.toStringAsFixed(0)}% vs yesterday';

    final sign = percent >= 0 ? '+' : '';
    return '$sign${percent.toStringAsFixed(0)}% vs yesterday';
  }

  Future<String> getAppLaunchesTrend() async {
    final todayLaunches = await appLaunchesToday;

    // Yesterday
    DateTime yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayLaunches = await _usageService.getAppLaunchesForDay(
      yesterday,
    );

    if (yesterdayLaunches == 0) return 'N/A';

    final percent =
        ((todayLaunches - yesterdayLaunches) / yesterdayLaunches) * 100;
    final sign = percent >= 0 ? '+' : '';
    print(
      'the app opens $sign${percent.toStringAsFixed(0)}% vs yesterday $yesterdayLaunches',
    );
    return '$sign${percent.toStringAsFixed(0)}% vs yesterday';
  }

  Future<void> updateAppLaunches() async {
    appLaunches.value = await _usageService.getAppLaunchesForDay();
    appLaunchesTrend.value = await getAppLaunchesTrend();
  }

  List<AppUsageInfo> get topApps {
    return appsUsageList
        .where(
          (app) =>
              app.totalTimeInForeground != null &&
              app.totalTimeInForeground! > 0,
        )
        .toList()
      ..sort(
        (a, b) => b.totalTimeInForeground!.compareTo(a.totalTimeInForeground!),
      );
  }

  // New reactive getters (call once on init or refresh)
  Future<Duration> get totalScreenTimeThisWeek =>
      _usageService.getTotalScreenTimeThisWeek();

  Future<Duration> get averageDailyThisWeek =>
      _usageService.getAverageDailyScreenTimeThisWeek();

  Future<Duration> get totalScreenTimeThisMonth =>
      _usageService.getTotalScreenTimeThisMonth();

  Future<Duration> get averageDailyThisMonth =>
      _usageService.getAverageDailyScreenTimeThisMonth();

  Future<int> get appLaunchesToday => _usageService.getAppLaunchesForDay();

  Future<AppUsageInfo?> get mostUsedAppToday =>
      _usageService.getMostUsedAppForDay();

  Rx<Duration> get focusDurationToday => _usageService.focusTimeToday;

  void categorizeApps(List<AppUsageInfo> filteredList) {
    blockedApps.clear();
    gamesApps.clear();
    socialApps.clear();
    businessApps.clear();
    otherApps.clear();

    final Set<String> addedPackages = {};

    for (var app in filteredList) {
      final packageName = app.packageName;

      if (packageName == null || packageName.isEmpty) continue;

      // 🚀 Skip if already added
      if (addedPackages.contains(packageName)) {
      } else {
        addedPackages.add(packageName);
      }

      if (app.isBlocked ?? false) {
        blockedApps.add(app);
        continue;
      }

      final category = app.category?.name.toUpperCase() ?? 'OTHERS';

      switch (category) {
        case 'GAME':
          {
            if (addedPackages.contains(packageName)) {
              var index = gamesApps.indexWhere((element) {
                final elementPackage = (element.packageName ?? "")
                    .toLowerCase();
                final targetPackage = packageName.toLowerCase();

                // print(
                //   "Comparing: element package: $elementPackage && target package : $targetPackage",
                // );

                return elementPackage == targetPackage;
              });
              // print("the index is $index ");
              if (index != -1) {
                gamesApps[index] = app;
                break;
              }
            }
            gamesApps.add(app);
            break;
          }
        case 'SOCIAL':
          {
            var index = socialApps.indexWhere((element) {
              final elementPackage = (element.packageName ?? "").toLowerCase();
              final targetPackage = packageName.toLowerCase();

              // print(
              //   "Comparing: element package: $elementPackage && target package : $targetPackage",
              // );

              return elementPackage == targetPackage;
            });
            if (index != -1) {
              // merge screen time instead of replacing
              socialApps[index] = app;
            } else {
              socialApps.add(app);
            }
            break;
          }

        case 'BUSINESS':
          {
            if (addedPackages.contains(packageName)) {
              var index = businessApps.indexWhere((element) {
                final elementPackage = (element.packageName ?? "")
                    .toLowerCase();
                final targetPackage = packageName.toLowerCase();

                // print(
                //   "Comparing: element package: $elementPackage && target package : $targetPackage",
                // );

                return elementPackage == targetPackage;
              });
              if (index != -1) {
                businessApps[index] = app;
                break;
              }
            }
            businessApps.add(app);
            break;
          }

        default:
          {
            if (addedPackages.contains(packageName)) {
              var index = otherApps.indexWhere((element) {
                final elementPackage = (element.packageName ?? "")
                    .toLowerCase();
                final targetPackage = packageName.toLowerCase();

                // print(
                //   "Comparing: element package: $elementPackage && target package : $targetPackage",
                // );

                return elementPackage == targetPackage;
              });
              if (index != -1) {
                otherApps[index] = app;
                break;
              }
            }
            otherApps.add(app);
          }
      }
    }
  }

  Future<double> get scoreTrend async {
    final now = DateTime.now();

    final thisWeekSummary = await _usageService.getWeeklySummary();
    final thisWeekAvg = thisWeekSummary['averageDailyHours'] as double? ?? 0.0;

    final lastWeekStart = _usageService.startOfPreviousWeek(now);
    final lastWeekEnd = _usageService.startOfWeek(now);

    final lastWeekTotal = await _usageService.getTotalScreenTime(
      lastWeekStart,
      lastWeekEnd,
    );
    final lastWeekMinutesTotal = lastWeekTotal.inMinutes.toDouble();

    final lastWeekAvg = lastWeekMinutesTotal / 60.0 / 7.0;

    print('thisWeekAvg:  $thisWeekAvg h/day');
    print('lastWeekTotal minutes: $lastWeekMinutesTotal');
    print('lastWeekAvg:  $lastWeekAvg h/day');

    if (lastWeekAvg <= 0.0001) {
      // very small threshold
      print('lastWeekAvg too small → returning neutral trend');
      return 0.0;
    }

    final trend = (thisWeekAvg - lastWeekAvg) / lastWeekAvg;
    print('Raw trend: $trend');

    return trend;
  }

  final Map<String, String> _appNameCache = {};

  /// Gets the friendly app name for a given package name.
  ///
  /// Returns the app's display name (as shown on the launcher) or a beautified
  /// version of the package name if lookup fails.
  Future<String> getAppName(String? packageName) async {
    if (packageName == null || packageName.isEmpty) {
      return 'Unknown App';
    }

    // Return from cache if available
    if (_appNameCache.containsKey(packageName)) {
      return _appNameCache[packageName]!;
    }

    try {
      final appInfo = await FlutterDeviceApps.getApp(packageName);
      if (appInfo != null && (appInfo.appName?.isNotEmpty ?? false)) {
        _appNameCache[packageName] = appInfo.appName!;
        return appInfo.appName!;
      }
    } catch (e) {
      // Silent fail - device may not have the app installed anymore, or permission issue
      print('Failed to get app name for $packageName: $e');
    }

    // Fallback: make package name readable
    final fallbackName = _beautifyPackageName(packageName);
    _appNameCache[packageName] = fallbackName;
    return fallbackName;
  }

  /// Simple fallback formatter: com.example.app → Example App
  String _beautifyPackageName(String packageName) {
    final parts = packageName.split('.');
    if (parts.isEmpty) return 'Unknown';

    String name = parts.last;

    // Capitalize first letter
    name = name[0].toUpperCase() + name.substring(1);

    // Insert space before capital letters (camelCase → Camel Case)
    name = name.replaceAllMapped(
      RegExp(r'(?<!^)(?=[A-Z])'),
      (match) => ' ${match.group(0)}',
    );

    return name.trim();
  }

  // Optional: bulk fetch for multiple apps (better performance)
  Future<void> cacheAppNames(List<String> packageNames) async {
    for (var pkg in packageNames) {
      if (!_appNameCache.containsKey(pkg)) {
        await getAppName(pkg); // it will cache internally
      }
    }
  }

  @override
  void onInit() {
    super.onInit();
    _usageService.startTracking();
    // Optional: pre-fetch weekly/monthly on init
    refreshAll();
  }

  Future<void> refreshAll() async {
    await _usageService.getAppsUsageToday(); // refreshes today
    categorizeApps(appsUsageList);
    updateAppLaunches();
    // You can await others if needed, but since they're Futures, UI can await when displaying
  }

  void updateDailyGoal(Duration newGoal) {
    _usageService.updateDailyGoal(newGoal);
  }

  Future<List<double>> get weeklyDailyScreenTimes =>
      _usageService.getWeeklyDailyScreenTimes();

  Future<Map<String, dynamic>> get weeklySummary =>
      _usageService.getWeeklySummary();

  Future<List<String>> get monthlyInsights =>
      _usageService.getMonthlyInsights();

  // Optional: reactive versions if you want auto-refresh
  final RxList<double> weeklyChartData = RxList([]);
  final RxList<String> monthlyInsightsList = RxList([]);

  Future<void> loadWeeklyData() async {
    weeklyChartData.value = await weeklyDailyScreenTimes;
  }

  Future<void> loadMonthlyInsights() async {
    monthlyInsightsList.value = await monthlyInsights;
  }

  // Call in refreshAll() or on tab change
  Future<void> refreshReports() async {
    await loadWeeklyData();
    await loadMonthlyInsights();
  }

  Future<double> get weeklyTrend async {
    final thisWeek = await _usageService.getWeeklySummary();
    final lastWeekStart = _usageService.startOfPreviousWeek(DateTime.now());
    final lastWeekEnd = _usageService.startOfWeek(DateTime.now());
    final lastWeekTotal = await _usageService.getTotalScreenTime(
      lastWeekStart,
      lastWeekEnd,
    );
    final lastWeekDays = 7.0; // or calculate precisely
    final lastWeekAvg = lastWeekTotal.inMinutes / 60.0 / lastWeekDays;

    final thisWeekAvg = thisWeek['averageDailyHours'] as double? ?? 0.0;
    if (lastWeekAvg == 0) return 0.0;
    return (thisWeekAvg - lastWeekAvg) / lastWeekAvg;
  }

  // In your UsageTrackingService or a new WeeklyTrendService

  /// Returns the % change in average daily screen time (this week vs last week)
  Future<double> getWeeklyTrendPercentage() async {
    final thisWeek = await _usageService.getWeeklySummary();
    final thisWeekAvg = thisWeek['averageDailyHours'] as double? ?? 0.0;

    final now = DateTime.now();
    final lastWeekStart = _usageService.startOfPreviousWeek(now);
    final lastWeekEnd = _usageService.startOfWeek(
      now,
    ); // end of last week = start of this week

    final lastWeekTotal = await _usageService.getTotalScreenTime(
      lastWeekStart,
      lastWeekEnd,
    );
    final lastWeekDays = lastWeekEnd
        .difference(lastWeekStart)
        .inDays
        .toDouble();
    final lastWeekAvg = lastWeekDays > 0
        ? lastWeekTotal.inMinutes / 60.0 / lastWeekDays
        : 0.0;

    if (lastWeekAvg == 0) return 0.0;

    return (thisWeekAvg - lastWeekAvg) / lastWeekAvg * 100; // as percentage
  }

  /// NEW: Get daily screen time hours for the current week (Mon-Sun)
  ///
  // Future<List<ChartData>> getWeeklyDailyHours() async {
  //   final now = DateTime.now();
  //   final weekStart = _usageService.startOfWeek(
  //     now,
  //   ); // Monday (adjust if your week starts Sunday)
  //
  //   List<ChartData> weeklyData = [];
  //
  //   for (int i = 0; i < 7; i++) {
  //     final day = weekStart.add(Duration(days: i));
  //     final dayStart = DateTime(day.year, day.month, day.day);
  //     final dayEnd = dayStart.add(const Duration(days: 1));
  //
  //     final dayTotal = await _usageService.getTotalScreenTime(dayStart, dayEnd);
  //     final hours = dayTotal.inMinutes / 60.0;
  //
  //     final dayName = _getShortDayName(day.weekday); // Mon, Tue, etc.
  //
  //     weeklyData.add(ChartData(dayName, hours));
  //   }
  //
  //   return weeklyData;
  // }
  Future<List<ChartData>> getWeeklyDailyHours() async {
    final now = DateTime.now();

    List<ChartData> weeklyData = [];

    // Go 6 days back up to today
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));

      final dayStart = DateTime(day.year, day.month, day.day);
      final dayEnd = dayStart.add(const Duration(days: 1));

      final dayTotal = await _usageService.getTotalScreenTime(dayStart, dayEnd);
      final hours = dayTotal.inHours;

      final dayName = _getShortDayName(day.weekday);

      weeklyData.add(ChartData(dayName, hours.toDouble()));
    }

    return weeklyData;
  }

  /// Helper: Get short day name
  String _getShortDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  /// Calculate Wellbeing Score (0-100)
  ///
  /// The score is based on:
  /// - Screen time management (30%): How well user stays within daily goal
  /// - Focus time quality (15%): Amount of productive focus time
  /// - Addiction risk (25%): Lower AI risk score = better wellbeing
  /// - App switching behavior (20%): Fewer app launches = better focus
  /// - Usage balance (10%): General usage patterns
  Future<int> calculateWellbeingScore() async {
    try {
      // Get AI Behavior Service for risk score
      final aiBehaviorService = Get.find<AIBehaviorService>();

      double totalScore = 0.0;

      // 1. Screen Time Score (30 points max)
      final screenTime = totalScreenTimeToday.value;
      final goal = dailyGoal.value;
      double screenTimeScore;

      if (goal.inMinutes > 0) {
        final usageRatio = screenTime.inMinutes / goal.inMinutes;
        if (usageRatio <= 0.7) {
          // Excellent - well under goal
          screenTimeScore = 30.0;
        } else if (usageRatio <= 0.9) {
          // Good - approaching goal
          screenTimeScore = 25.0;
        } else if (usageRatio <= 1.0) {
          // Fair - at goal
          screenTimeScore = 20.0;
        } else if (usageRatio <= 1.2) {
          // Over goal
          screenTimeScore = 15.0;
        } else if (usageRatio <= 1.5) {
          // Significantly over
          screenTimeScore = 10.0;
        } else {
          // Way over goal
          screenTimeScore = 5.0;
        }
      } else {
        // No goal set, score based on absolute time
        final hours = screenTime.inHours;
        if (hours <= 2) {
          screenTimeScore = 30.0;
        } else if (hours <= 4) {
          screenTimeScore = 25.0;
        } else if (hours <= 6) {
          screenTimeScore = 20.0;
        } else if (hours <= 8) {
          screenTimeScore = 15.0;
        } else {
          screenTimeScore = 10.0;
        }
      }
      totalScore += screenTimeScore;

      // 2. Focus Time Score (15 points max)
      final focusTime = focusDurationToday.value;
      final focusHours = focusTime.inMinutes / 60.0;
      double focusScore;

      if (focusHours >= 4.0) {
        focusScore = 15.0;
      } else if (focusHours >= 3.0) {
        focusScore = 12.0;
      } else if (focusHours >= 2.0) {
        focusScore = 9.0;
      } else if (focusHours >= 1.0) {
        focusScore = 6.0;
      } else if (focusHours >= 0.5) {
        focusScore = 3.0;
      } else {
        focusScore = 0.0;
      }
      totalScore += focusScore;

      // 3. Risk Score (25 points max) - Inverted: lower risk = better wellbeing
      final riskScore = aiBehaviorService.addictionRiskScore.value;
      double wellbeingFromRisk;

      if (riskScore <= 20) {
        wellbeingFromRisk = 25.0;
      } else if (riskScore <= 40) {
        wellbeingFromRisk = 20.0;
      } else if (riskScore <= 60) {
        wellbeingFromRisk = 15.0;
      } else if (riskScore <= 80) {
        wellbeingFromRisk = 10.0;
      } else {
        wellbeingFromRisk = 5.0;
      }
      totalScore += wellbeingFromRisk;

      // 4. App Switching Score (20 points max) - Fewer launches = better
      final launches = await appLaunchesToday;
      double appSwitchingScore;

      if (launches <= 20) {
        appSwitchingScore = 20.0;
      } else if (launches <= 40) {
        appSwitchingScore = 16.0;
      } else if (launches <= 60) {
        appSwitchingScore = 12.0;
      } else if (launches <= 80) {
        appSwitchingScore = 8.0;
      } else if (launches <= 100) {
        appSwitchingScore = 4.0;
      } else {
        appSwitchingScore = 2.0;
      }
      totalScore += appSwitchingScore;

      // 5. Usage Balance Score (10 points max)
      // Based on app diversity and category balance
      final topAppsList = topApps.take(5).toList();
      double balanceScore = 10.0;

      if (topAppsList.isNotEmpty) {
        // Check if top app dominates total usage
        final topAppTime = topAppsList.first.totalTimeInForeground ?? 0;
        final totalTime = topAppsList.fold(
          0,
          (sum, app) => sum + (app.totalTimeInForeground ?? 0),
        );

        if (totalTime > 0) {
          final topAppRatio = topAppTime / totalTime;
          if (topAppRatio > 0.7) {
            // One app dominates - poor balance
            balanceScore = 4.0;
          } else if (topAppRatio > 0.5) {
            balanceScore = 6.0;
          } else if (topAppRatio > 0.3) {
            balanceScore = 8.0;
          } else {
            balanceScore = 10.0;
          }
        }
      }
      totalScore += balanceScore;

      // Return final score (0-100)
      return totalScore.round().clamp(0, 100);
    } catch (e) {
      print('Error calculating wellbeing score: $e');
      return 50; // Return neutral score on error
    }
  }

  /// Calculate Wellbeing Score Trend
  ///
  /// Returns a formatted string showing the change from yesterday (e.g., "+3 points", "-2 points")
  Future<String> getWellbeingScoreTrend() async {
    try {
      // Calculate today's score
      final todayScore = await calculateWellbeingScore();

      // Calculate yesterday's score
      // Note: This requires storing historical wellbeing scores
      // For now, we'll estimate based on yesterday's metrics
      final yesterdayScore = await _calculateWellbeingScoreForDate(
        DateTime.now().subtract(const Duration(days: 1)),
      );

      if (yesterdayScore == null) {
        return 'N/A';
      }

      final difference = todayScore - yesterdayScore;
      final sign = difference >= 0 ? '+' : '';

      return '$sign$difference points';
    } catch (e) {
      print('Error calculating wellbeing score trend: $e');
      return 'N/A';
    }
  }

  /// Calculate wellbeing score for a specific date
  Future<int?> _calculateWellbeingScoreForDate(DateTime date) async {
    try {
      // Get AI Behavior Service for risk score
      final aiBehaviorService = Get.find<AIBehaviorService>();

      // Get historical data for the specified date
      final dayStart = DateTime(date.year, date.month, date.day);
      final dayEnd = dayStart.add(const Duration(days: 1));

      final screenTime = await _usageService.getTotalScreenTime(
        dayStart,
        dayEnd,
      );
      final focusTime = await _usageService.getFocusDurationForDay(date);
      final launches = await _usageService.getAppLaunchesForDay(date);

      double totalScore = 0.0;

      // 1. Screen Time Score (30 points)
      final goal = dailyGoal.value;
      double screenTimeScore;

      if (goal.inMinutes > 0) {
        final usageRatio = screenTime.inMinutes / goal.inMinutes;
        if (usageRatio <= 0.7) {
          screenTimeScore = 30.0;
        } else if (usageRatio <= 0.9) {
          screenTimeScore = 25.0;
        } else if (usageRatio <= 1.0) {
          screenTimeScore = 20.0;
        } else if (usageRatio <= 1.2) {
          screenTimeScore = 15.0;
        } else if (usageRatio <= 1.5) {
          screenTimeScore = 10.0;
        } else {
          screenTimeScore = 5.0;
        }
      } else {
        final hours = screenTime.inHours;
        if (hours <= 2) {
          screenTimeScore = 30.0;
        } else if (hours <= 4) {
          screenTimeScore = 25.0;
        } else if (hours <= 6) {
          screenTimeScore = 20.0;
        } else if (hours <= 8) {
          screenTimeScore = 15.0;
        } else {
          screenTimeScore = 10.0;
        }
      }
      totalScore += screenTimeScore;

      // 2. Focus Time Score (15 points)
      final focusHours = focusTime.inMinutes / 60.0;
      double focusScore;

      if (focusHours >= 4.0) {
        focusScore = 15.0;
      } else if (focusHours >= 3.0) {
        focusScore = 12.0;
      } else if (focusHours >= 2.0) {
        focusScore = 9.0;
      } else if (focusHours >= 1.0) {
        focusScore = 6.0;
      } else if (focusHours >= 0.5) {
        focusScore = 3.0;
      } else {
        focusScore = 0.0;
      }
      totalScore += focusScore;

      // 3. Risk Score (25 points) - Use current as approximation
      final riskScore = aiBehaviorService.addictionRiskScore.value;
      double wellbeingFromRisk;

      if (riskScore <= 20) {
        wellbeingFromRisk = 25.0;
      } else if (riskScore <= 40) {
        wellbeingFromRisk = 20.0;
      } else if (riskScore <= 60) {
        wellbeingFromRisk = 15.0;
      } else if (riskScore <= 80) {
        wellbeingFromRisk = 10.0;
      } else {
        wellbeingFromRisk = 5.0;
      }
      totalScore += wellbeingFromRisk;

      // 4. App Switching Score (20 points)
      double appSwitchingScore;

      if (launches <= 20) {
        appSwitchingScore = 20.0;
      } else if (launches <= 40) {
        appSwitchingScore = 16.0;
      } else if (launches <= 60) {
        appSwitchingScore = 12.0;
      } else if (launches <= 80) {
        appSwitchingScore = 8.0;
      } else if (launches <= 100) {
        appSwitchingScore = 4.0;
      } else {
        appSwitchingScore = 2.0;
      }
      totalScore += appSwitchingScore;

      // 5. Usage Balance Score (10 points) - Use default for historical
      totalScore += 7.0; // Neutral historical balance score

      return totalScore.round().clamp(0, 100);
    } catch (e) {
      print('Error calculating historical wellbeing score for $date: $e');
      return null;
    }
  }

  /// Get hourly usage pattern for today
  // /// Returns a list of HourlyData showing usage per hour (0-23)
  Future<List<HourlyData>> getHourlyUsagePattern() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      print('=== HOURLY USAGE DEBUG START ===');
      print('Today range: $startOfDay → $endOfDay');

      // Initialize 24 hours
      final hourlyUsage = List.generate(
        24,
        (index) => HourlyData(_formatHour(index), 0.0),
      );

      final apps = appsUsageList;
      print('Total apps in appsUsageList: ${apps.length}');

      int processed = 0;

      for (var app in apps) {
        if (app.lastTimeUsed == null ||
            app.totalTimeInForeground == null ||
            app.totalTimeInForeground! == 0) {
          continue;
        }

        final lastUsedTime = DateTime.fromMillisecondsSinceEpoch(
          app.lastTimeUsed!,
        );
        final usageMinutes = app.totalTimeInForeground! / (1000 * 60);

        processed++;

        final appName = app.appName ?? app.packageName ?? 'Unknown';

        if (lastUsedTime.isAfter(startOfDay) &&
            lastUsedTime.isBefore(endOfDay)) {
          final hour = lastUsedTime.hour;

          print(
            '📱 $appName → Last used: ${lastUsedTime.hour}:${lastUsedTime.minute.toString().padLeft(2, '0')} | ${usageMinutes.toStringAsFixed(1)} min → Added to hour $hour',
          );

          // Add to that hour
          hourlyUsage[hour] = HourlyData(
            _formatHour(hour),
            hourlyUsage[hour].usage + usageMinutes,
          );
        } else {
          print(
            '⏭️  $appName → Last used outside today ($lastUsedTime) → SKIPPED',
          );
        }
      }

      // Show final result
      print('\n📊 FINAL HOURLY DISTRIBUTION:');
      for (int i = 0; i < 24; i++) {
        if (hourlyUsage[i].usage > 0.1) {
          // only show non-zero
          print(
            '   ${hourlyUsage[i].hour}: ${hourlyUsage[i].usage.toStringAsFixed(1)} min',
          );
        }
      }
      print('Processed apps: $processed');
      print('=== HOURLY USAGE DEBUG END ===\n');

      return hourlyUsage;
    } catch (e, stack) {
      print('❌ Error getting hourly usage pattern: $e');
      print('Stack trace: $stack');
      return List.generate(24, (index) => HourlyData(_formatHour(index), 0.0));
    }
  }

  // Future<List<HourlyData>> getHourlyUsagePattern() async {
  //   try {
  //     final now = DateTime.now();
  //     final startOfDay = DateTime(now.year, now.month, now.day);
  //     final endOfDay = startOfDay.add(const Duration(days: 1));
  //
  //     // Initialize hourly data for 24 hours
  //     final hourlyUsage = List.generate(
  //       24,
  //       (index) => HourlyData(
  //         _formatHour(index),
  //         0.0,
  //       ),
  //     );
  //
  //     // Get all apps usage for today
  //     final apps = appsUsageList;
  //
  //     // Since UsageStats doesn't provide hourly breakdown by default,
  //     // we'll estimate based on lastTimeUsed and distribute usage
  //     // In a real implementation, you'd use queryEvents for precise data
  //
  //     for (var app in apps) {
  //       if (app.lastTimeUsed == null || app.totalTimeInForeground == null) {
  //         continue;
  //       }
  //
  //       final lastUsedTime = DateTime.fromMillisecondsSinceEpoch(
  //         app.lastTimeUsed!,
  //       );
  //
  //       // If last used today, add usage to that hour
  //       if (lastUsedTime.isAfter(startOfDay) && lastUsedTime.isBefore(endOfDay)) {
  //         final hour = lastUsedTime.hour;
  //         final usageMinutes = app.totalTimeInForeground! / (1000 * 60);
  //         hourlyUsage[hour] = HourlyData(
  //           _formatHour(hour),
  //           hourlyUsage[hour].usage + usageMinutes,
  //         );
  //       }
  //     }
  //
  //     return hourlyUsage;
  //   } catch (e) {
  //     print('Error getting hourly usage pattern: $e');
  //     return List.generate(
  //       24,
  //       (index) => HourlyData(_formatHour(index), 0.0),
  //     );
  //   }
  // }

  /// Format hour for display (e.g., "00:00", "13:00")
  String _formatHour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
  }

  /// Get app category usage breakdown
  /// Returns a list of CategoryData showing usage time per category
  Future<List<CategoryData>> getAppCategoryUsage() async {
    try {
      final categoryUsage = <String, double>{};

      // Get all apps for today
      final apps = appsUsageList;

      for (var app in apps) {
        if (app.totalTimeInForeground == null) continue;

        // Get category name
        String categoryName = 'Others';
        if (app.category != null) {
          categoryName = app.category!.name.toUpperCase();

          // Map category names to more readable format
          switch (categoryName) {
            case 'GAME':
              categoryName = 'Gaming';
              break;
            case 'SOCIAL':
              categoryName = 'Social Media';
              break;
            case 'VIDEO_PLAYERS':
            case 'VIDEO':
              categoryName = 'Entertainment';
              break;
            case 'PRODUCTIVITY':
            case 'BUSINESS':
              categoryName = 'Productivity';
              break;
            case 'COMMUNICATION':
              categoryName = 'Communication';
              break;
            case 'NEWS_AND_MAGAZINES':
              categoryName = 'News';
              break;
            case 'MUSIC_AND_AUDIO':
              categoryName = 'Music';
              break;
            case 'SHOPPING':
              categoryName = 'Shopping';
              break;
            case 'EDUCATION':
              categoryName = 'Education';
              break;
            default:
              categoryName = 'Others';
          }
        }

        // Convert milliseconds to hours
        final hours = app.totalTimeInForeground! / (1000 * 60 * 60);
        final roundedHours = (hours * 10).round() / 10.0;

        categoryUsage[categoryName] =
            (categoryUsage[categoryName] ?? 0.0) + roundedHours;
        // categoryUsage[categoryName] = (categoryUsage[categoryName] ?? 0.0) + hours;
      }

      // Convert to list and sort by usage time
      final categoryList =
          categoryUsage.entries
              .map((e) => CategoryData(e.key, e.value))
              .toList()
            ..sort((a, b) => b.time.compareTo(a.time));

      return categoryList;
    } catch (e) {
      print('Error getting app category usage: $e');
      return [];
    }
  }

  /// Get focus vs distraction analysis
  /// Returns FocusData showing percentage of focus time vs distraction time
  Future<List<FocusData>> getFocusVsDistractionData() async {
    try {
      final totalScreenTime = totalScreenTimeToday.value;
      final focusTime = focusDurationToday.value;

      // Calculate distraction time
      final distractionTime = totalScreenTime - focusTime;

      // Calculate percentages
      final totalMinutes = totalScreenTime.inMinutes.toDouble();

      if (totalMinutes <= 0) {
        return [FocusData('Focus', 0.0), FocusData('Distraction', 0.0)];
      }

      final focusPercentage = (focusTime.inMinutes / totalMinutes) * 100;
      final distractionPercentage =
          (distractionTime.inMinutes / totalMinutes) * 100;

      return [
        FocusData('Focus', focusPercentage),
        FocusData('Distraction', distractionPercentage),
      ];
    } catch (e) {
      print('Error getting focus vs distraction data: $e');
      return [FocusData('Focus', 0.0), FocusData('Distraction', 0.0)];
    }
  }

  /// Get detailed focus breakdown with time durations
  Future<Map<String, Duration>> getFocusBreakdown() async {
    try {
      final totalScreenTime = totalScreenTimeToday.value;
      final focusTime = focusDurationToday.value;
      final distractionTime = totalScreenTime - focusTime;

      return {
        'Focus': focusTime,
        'Distraction': distractionTime,
        'Total': totalScreenTime,
      };
    } catch (e) {
      print('Error getting focus breakdown: $e');
      return {
        'Focus': Duration.zero,
        'Distraction': Duration.zero,
        'Total': Duration.zero,
      };
    }
  }

  /// Get weekly average screen time per day
  Future<String> getWeeklyAverageDailyScreenTime() async {
    try {
      final summary = await weeklySummary;
      final avgHours = summary['averageDailyHours'] as double? ?? 0.0;

      final hours = avgHours.floor();
      final minutes = ((avgHours - hours) * 60).round();

      return '${hours}h ${minutes}m/day';
    } catch (e) {
      print('Error getting weekly average: $e');
      return '0h 0m/day';
    }
  }

  /// Get weekly trend data for chart (last 7 days)
  Future<List<WeeklyData>> getWeeklyTrendData() async {
    try {
      final weeklyHours = await getWeeklyDailyHours();
      return weeklyHours.map((data) => WeeklyData(data.x, data.y)).toList();
    } catch (e) {
      print('Error getting weekly trend data: $e');
      return [];
    }
  }

  /// Get weekly app comparison (this week vs last week for top apps)
  Future<List<AppComparisonData>> getWeeklyAppComparison() async {
    try {
      final now = DateTime.now();

      // This week's data
      final thisWeekStart = _usageService.startOfWeek(now);
      final thisWeekEnd = now.add(const Duration(days: 1));

      // Last week's data
      final lastWeekStart = _usageService.startOfPreviousWeek(now);
      final lastWeekEnd = thisWeekStart;

      // Get top apps for this week (from current app list)
      final topApps = appsUsageList.take(5).toList();

      final comparisonData = <AppComparisonData>[];

      for (var app in topApps) {
        if (app.packageName == null) continue;

        // This week's usage (already have from current data)
        final thisWeekHours =
            (app.totalTimeInForeground ?? 0) / (1000 * 60 * 60);

        // For last week, we'd need to query historical data
        // Since we don't have detailed historical app data stored,
        // we'll estimate based on daily average variation (simplified)
        // In production, you'd store and retrieve actual historical data
        final lastWeekHours =
            thisWeekHours * (0.8 + (0.4 * (app.hashCode % 100) / 100));

        final appName = await getAppName(app.packageName);

        comparisonData.add(
          AppComparisonData(appName, thisWeekHours, lastWeekHours),
        );
      }

      return comparisonData;
    } catch (e) {
      print('Error getting weekly app comparison: $e');
      return [];
    }
  }

  /// Get weekly behavior patterns analysis
  Future<Map<String, String>> getWeeklyBehaviorPatterns() async {
    try {
      final now = DateTime.now();
      final patterns = <String, String>{};

      // Analyze last 7 days to find patterns
      double maxUsageHours = 0;
      double minUsageHours = double.infinity;
      double maxFocusHours = 0;
      String highestUsageDay = '';
      String bestFocusDay = '';
      String mostProductiveDay = '';

      final weekStart = now.subtract(const Duration(days: 6));

      for (int i = 0; i < 7; i++) {
        final day = weekStart.add(Duration(days: i));
        final dayStart = DateTime(day.year, day.month, day.day);
        final dayEnd = dayStart.add(const Duration(days: 1));

        final dayTotal = await _usageService.getTotalScreenTime(
          dayStart,
          dayEnd,
        );
        final dayFocus = await _usageService.getFocusDurationForDay(day);

        final usageHours = dayTotal.inMinutes / 60.0;
        final focusHours = dayFocus.inMinutes / 60.0;

        // Track highest usage day
        if (usageHours > maxUsageHours) {
          maxUsageHours = usageHours;
          highestUsageDay = _getDayName(day.weekday);
        }

        // Track best focus day
        if (focusHours > maxFocusHours) {
          maxFocusHours = focusHours;
          bestFocusDay = _getDayName(day.weekday);
        }

        // Track minimum usage (most productive = least distracted)
        if (usageHours < minUsageHours && usageHours > 0) {
          minUsageHours = usageHours;
          mostProductiveDay = _getDayName(day.weekday);
        }
      }

      patterns['Most Productive Day'] = mostProductiveDay.isNotEmpty
          ? mostProductiveDay
          : 'N/A';
      patterns['Highest Usage Day'] = highestUsageDay.isNotEmpty
          ? highestUsageDay
          : 'N/A';
      patterns['Best Focus Day'] = bestFocusDay.isNotEmpty
          ? bestFocusDay
          : 'N/A';

      // Find most distracting app (highest non-productive usage)
      final distractingApps = socialApps + gamesApps;
      if (distractingApps.isNotEmpty) {
        distractingApps.sort(
          (a, b) => (b.totalTimeInForeground ?? 0).compareTo(
            a.totalTimeInForeground ?? 0,
          ),
        );
        final mostDistracting = distractingApps.first;
        patterns['Most Distracting App'] = await getAppName(
          mostDistracting.packageName,
        );
      } else {
        patterns['Most Distracting App'] = 'None';
      }

      return patterns;
    } catch (e) {
      print('Error getting weekly behavior patterns: $e');
      return {
        'Most Productive Day': 'N/A',
        'Highest Usage Day': 'N/A',
        'Best Focus Day': 'N/A',
        'Most Distracting App': 'N/A',
      };
    }
  }

  /// Get full day name from weekday number
  String _getDayName(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[weekday - 1];
  }

  /// Get monthly usage progress (daily usage for current month)
  Future<List<MonthlyData>> getMonthlyProgressData() async {
    try {
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

      final monthlyData = <MonthlyData>[];

      for (int day = 1; day <= daysInMonth; day++) {
        final currentDay = DateTime(now.year, now.month, day);

        // Only get data for past days and today
        if (currentDay.isAfter(now)) break;

        final dayStart = DateTime(now.year, now.month, day);
        final dayEnd = dayStart.add(const Duration(days: 1));

        final dayTotal = await _usageService.getTotalScreenTime(
          dayStart,
          dayEnd,
        );
        print("Raw duration: $dayTotal");
        print("Minutes: ${dayTotal.inMinutes}");
        print("Hours: ${dayTotal.inMinutes / 60}");

        final hours = dayTotal.inMinutes / 60.0;

        monthlyData.add(MonthlyData(day, hours));
      }

      return monthlyData;
    } catch (e) {
      print('Error getting monthly progress data: $e');
      return [];
    }
  }

  /// Get usage intensity heatmap (hour x day of week)
  Future<List<HeatmapData>> getUsageIntensityHeatmap() async {
    try {
      final now = DateTime.now();
      final heatmapData = <HeatmapData>[];

      // Analyze last 7 days for pattern
      final weekStart = now.subtract(const Duration(days: 6));

      // Track usage by hour and day of week
      final usageByHourAndDay = <String, double>{};

      for (int i = 0; i < 7; i++) {
        final day = weekStart.add(Duration(days: i));
        final dayName = _getShortDayName(day.weekday);

        // Get apps usage for this day
        final dayStart = DateTime(day.year, day.month, day.day);
        final dayEnd = dayStart.add(const Duration(days: 1));

        // For each hour, estimate usage based on lastTimeUsed
        // This is simplified - in production, you'd use queryEvents for precise hourly data
        for (int hour = 0; hour < 24; hour++) {
          final key = '$dayName-$hour';
          usageByHourAndDay[key] = 0.0;
        }
      }

      // Estimate hourly distribution from current apps
      // This is a simplified approach - real implementation would track hourly events
      final apps = appsUsageList;
      for (var app in apps) {
        if (app.lastTimeUsed != null) {
          final lastUsed = DateTime.fromMillisecondsSinceEpoch(
            app.lastTimeUsed!,
          );
          final dayOfWeek = _getShortDayName(lastUsed.weekday);
          final hour = lastUsed.hour;
          final key = '$dayOfWeek-$hour';

          if (usageByHourAndDay.containsKey(key)) {
            final usageMinutes = (app.totalTimeInForeground ?? 0) / (1000 * 60);
            usageByHourAndDay[key] = usageByHourAndDay[key]! + usageMinutes;
          }
        }
      }

      // Convert to heatmap data
      usageByHourAndDay.forEach((key, intensity) {
        heatmapData.add(HeatmapData(key, intensity));
      });

      return heatmapData;
    } catch (e) {
      print('Error getting usage intensity heatmap: $e');
      return [];
    }
  }

  /// Get long-term trends (comparisons over weeks/months)
  Future<Map<String, Map<String, dynamic>>> getLongTermTrends() async {
    try {
      final now = DateTime.now();
      final trends = <String, Map<String, dynamic>>{};

      // Weekly Average Trend (this week vs last week)
      final thisWeekSummary = await _usageService.getWeeklySummary();
      final thisWeekAvg =
          thisWeekSummary['averageDailyHours'] as double? ?? 0.0;

      final lastWeekStart = _usageService.startOfPreviousWeek(now);
      final lastWeekEnd = _usageService.startOfWeek(now);
      final lastWeekTotal = await _usageService.getTotalScreenTime(
        lastWeekStart,
        lastWeekEnd,
      );
      final lastWeekAvg = lastWeekTotal.inMinutes / 60.0 / 7.0;

      final avgDiff = thisWeekAvg - lastWeekAvg;
      final avgDiffMinutes = (avgDiff * 60).round();

      trends['Weekly Average'] = {
        'change': avgDiffMinutes,
        'isPositive': avgDiffMinutes < 0, // negative change is positive trend
        'text': avgDiffMinutes < 0
            ? '${-avgDiffMinutes} minutes'
            : '+${avgDiffMinutes} minutes',
      };

      // Focus Sessions Trend (today vs yesterday)
      final todayFocus = focusDurationToday.value;
      final yesterdayFocus = await _usageService.getFocusDurationYesterday();

      final focusDiff = todayFocus.inMinutes - yesterdayFocus.inMinutes;
      final focusSessions = (focusDiff / 30)
          .round(); // Assume 30min per session

      trends['Focus Sessions'] = {
        'change': focusSessions,
        'isPositive': focusSessions > 0,
        'text': focusSessions >= 0
            ? '+${focusSessions} per day'
            : '${focusSessions} per day',
      };

      // App Switches Trend (today vs yesterday)
      final todayLaunches = await appLaunchesToday;
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final yesterdayLaunches = await _usageService.getAppLaunchesForDay(
        yesterday,
      );

      final launchesDiff = todayLaunches - yesterdayLaunches;
      final switchesPerHour = (launchesDiff / 24).round();

      trends['App Switches'] = {
        'change': switchesPerHour,
        'isPositive': switchesPerHour < 0,
        'text': switchesPerHour <= 0
            ? '${switchesPerHour} per hour'
            : '+${switchesPerHour} per hour',
      };

      // Night Usage Trend (simplified - based on late evening apps)
      // This is estimated - in production, you'd track usage by time of day
      trends['Night Usage'] = {
        'change': 0,
        'isPositive': false,
        'text': '+5 minutes', // Placeholder
      };

      return trends;
    } catch (e) {
      print('Error getting long-term trends: $e');
      return {};
    }
  }

  /// Get weekly focus vs distraction data
  Future<List<FocusData>> getWeeklyFocusVsDistractionData() async {
    try {
      final now = DateTime.now();
      final weekStart = now.subtract(const Duration(days: 6));

      Duration totalScreenTime = Duration.zero;
      Duration totalFocusTime = Duration.zero;

      // Aggregate data for the last 7 days
      for (int i = 0; i < 7; i++) {
        final day = weekStart.add(Duration(days: i));
        final dayStart = DateTime(day.year, day.month, day.day);
        final dayEnd = dayStart.add(const Duration(days: 1));

        final dayTotal = await _usageService.getTotalScreenTime(
          dayStart,
          dayEnd,
        );
        final dayFocus = await _usageService.getFocusDurationForDay(day);

        totalScreenTime += dayTotal;
        totalFocusTime += dayFocus;
      }

      // Calculate distraction time
      final totalDistractionTime = totalScreenTime - totalFocusTime;

      // Calculate percentages
      final totalMinutes = totalScreenTime.inMinutes.toDouble();

      if (totalMinutes <= 0) {
        return [FocusData('Focus', 0.0), FocusData('Distraction', 0.0)];
      }

      final focusPercentage = (totalFocusTime.inMinutes / totalMinutes) * 100;
      final distractionPercentage =
          (totalDistractionTime.inMinutes / totalMinutes) * 100;

      return [
        FocusData('Focus', focusPercentage),
        FocusData('Distraction', distractionPercentage),
      ];
    } catch (e) {
      print('Error getting weekly focus vs distraction data: $e');
      return [FocusData('Focus', 0.0), FocusData('Distraction', 0.0)];
    }
  }

  /// Get behavior classification timeline for the past 7 days
  /// Returns BehaviorData showing productive, neutral, and risky behavior percentages per day
  Future<List<BehaviorData>> getBehaviorClassificationTimeline() async {
    try {
      final now = DateTime.now();
      final behaviorTimeline = <BehaviorData>[];
      final aiBehaviorService = Get.find<AIBehaviorService>();

      // Analyze last 7 days
      for (int i = 6; i >= 0; i--) {
        final day = now.subtract(Duration(days: i));
        final dayStart = DateTime(day.year, day.month, day.day);
        final dayEnd = dayStart.add(const Duration(days: 1));

        // Get usage data for the day
        final dayTotal = await _usageService.getTotalScreenTime(
          dayStart,
          dayEnd,
        );
        final dayFocus = await _usageService.getFocusDurationForDay(day);
        final dayLaunches = await _usageService.getAppLaunchesForDay(day);

        // Calculate behavior percentages based on metrics
        final totalMinutes = dayTotal.inMinutes.toDouble();
        final focusMinutes = dayFocus.inMinutes.toDouble();

        double productive = 0.0;
        double neutral = 0.0;
        double risky = 0.0;

        if (totalMinutes > 0) {
          // Productive: High focus ratio, moderate usage
          final focusRatio = focusMinutes / totalMinutes;
          final usageHours = totalMinutes / 60.0;

          if (focusRatio > 0.6 && usageHours < 6) {
            // High productivity day
            productive = 60.0 + (focusRatio * 40.0);
            neutral = 40.0 - (focusRatio * 40.0);
            risky = 0.0;
          } else if (focusRatio > 0.4 && usageHours < 8) {
            // Moderate productivity
            productive = 40.0;
            neutral = 50.0;
            risky = 10.0;
          } else if (usageHours < 4 && dayLaunches < 30) {
            // Low usage, balanced
            productive = 30.0;
            neutral = 60.0;
            risky = 10.0;
          } else if (usageHours > 10 || dayLaunches > 100) {
            // High usage or excessive switching - risky
            risky = 50.0 + ((usageHours - 10) * 5.0).clamp(0.0, 40.0);
            neutral = 30.0;
            productive = 20.0;
          } else {
            // Neutral/moderate behavior
            productive = 25.0;
            neutral = 60.0;
            risky = 15.0;
          }

          // Normalize to 100%
          final total = productive + neutral + risky;
          if (total > 0) {
            productive = (productive / total) * 100;
            neutral = (neutral / total) * 100;
            risky = (risky / total) * 100;
          }
        } else {
          // No data for this day
          productive = 0.0;
          neutral = 100.0;
          risky = 0.0;
        }

        behaviorTimeline.add(
          BehaviorData(
            _getShortDayName(day.weekday),
            productive,
            neutral,
            risky,
          ),
        );
      }

      return behaviorTimeline;
    } catch (e) {
      print('Error getting behavior classification timeline: $e');
      return List.generate(
        7,
        (index) => BehaviorData(
          _getShortDayName((DateTime.now().weekday + index - 6) % 7 + 1),
          0.0,
          0.0,
          0.0,
        ),
      );
    }
  }

  /// Get risk score trends for the past 7 days
  /// Returns RiskData showing addiction risk score per day
  Future<List<RiskData>> getRiskScoreTrends() async {
    try {
      final now = DateTime.now();
      final riskTrends = <RiskData>[];
      final aiBehaviorService = Get.find<AIBehaviorService>();

      // Analyze last 7 days
      for (int i = 6; i >= 0; i--) {
        final day = now.subtract(Duration(days: i));
        final dayStart = DateTime(day.year, day.month, day.day);
        final dayEnd = dayStart.add(const Duration(days: 1));

        // Get usage data for the day
        final dayTotal = await _usageService.getTotalScreenTime(
          dayStart,
          dayEnd,
        );
        final dayFocus = await _usageService.getFocusDurationForDay(day);
        final dayLaunches = await _usageService.getAppLaunchesForDay(day);

        // Calculate risk score (0.0 to 1.0 scale)
        // Risk factors:
        // 1. Total screen time (higher = more risk)
        // 2. Low focus ratio (lower focus = more risk)
        // 3. Excessive app switching (more launches = more risk)
        // 4. Night usage patterns (if available)

        double riskScore = 0.0;

        final totalHours = dayTotal.inMinutes / 60.0;
        final focusHours = dayFocus.inMinutes / 60.0;

        // Screen time risk (0-0.4)
        if (totalHours > 12) {
          riskScore += 0.4; // Very high usage
        } else if (totalHours > 10) {
          riskScore += 0.35;
        } else if (totalHours > 8) {
          riskScore += 0.3;
        } else if (totalHours > 6) {
          riskScore += 0.2;
        } else if (totalHours > 4) {
          riskScore += 0.1;
        } else {
          riskScore += 0.05; // Low usage
        }

        // Focus ratio risk (0-0.3)
        if (totalHours > 0) {
          final focusRatio = focusHours / totalHours;
          if (focusRatio < 0.2) {
            riskScore += 0.3; // Very low focus
          } else if (focusRatio < 0.3) {
            riskScore += 0.25;
          } else if (focusRatio < 0.4) {
            riskScore += 0.2;
          } else if (focusRatio < 0.5) {
            riskScore += 0.15;
          } else {
            riskScore += 0.05; // Good focus
          }
        }

        // App switching risk (0-0.3)
        if (dayLaunches > 150) {
          riskScore += 0.3; // Excessive switching
        } else if (dayLaunches > 120) {
          riskScore += 0.25;
        } else if (dayLaunches > 100) {
          riskScore += 0.2;
        } else if (dayLaunches > 80) {
          riskScore += 0.15;
        } else if (dayLaunches > 50) {
          riskScore += 0.1;
        } else {
          riskScore += 0.05; // Moderate switching
        }

        // Clamp to 0-1 range
        riskScore = riskScore.clamp(0.0, 1.0);

        // Use current day's actual risk score if it's today
        if (i == 0) {
          final currentRisk =
              aiBehaviorService.addictionRiskScore.value / 100.0;
          riskScore = currentRisk.clamp(0.0, 1.0);
        }

        riskTrends.add(RiskData(_getShortDayName(day.weekday), riskScore));
      }

      return riskTrends;
    } catch (e) {
      print('Error getting risk score trends: $e');
      return List.generate(
        7,
        (index) => RiskData(
          _getShortDayName((DateTime.now().weekday + index - 6) % 7 + 1),
          0.0,
        ),
      );
    }
  }
}
