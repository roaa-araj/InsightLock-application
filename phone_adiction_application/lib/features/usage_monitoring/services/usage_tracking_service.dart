import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_ce/hive.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:phone_adiction_application/core/utils/data_Helper.dart';
import 'package:phone_adiction_application/features/authentication/services/authentication_service.dart';
import 'package:usage_stats/usage_stats.dart';

import '../../../models/usage_models.dart';
import '../foreground_detector.dart';

class UsageTrackingService extends GetxService {
  final RxList<AppUsageInfo> _appUsageList = <AppUsageInfo>[].obs;
  final Rx<Duration> _totalScreenTimeToday = Duration.zero.obs;

  //final Rx<Duration> _totalYesterdayTime = Duration.zero.obs;
  final Rx<Duration> _focusTimeToday = Duration.zero.obs;

  //
  // Rx<Duration> _focusTimeYesterday = Duration.zero.obs;
  final Rx<Duration> _dailyGoal = const Duration(hours: 4).obs;

  List<AppUsageInfo> get appUsageList => _appUsageList;

  Duration get totalScreenTimeToday => _totalScreenTimeToday.value;

  // Duration get totalYesterdayTime => _totalYesterdayTime.value;

  Rx<Duration> get focusTimeToday => _focusTimeToday;

  Duration get dailyGoal => _dailyGoal.value;

  final authService = Get.find<AuthenticationService>();

  Future<void> startTracking() async {
    // print('[UsageTrackingService] Starting tracking service...');

    // Request usage stats permission
    bool? isGranted = await UsageStats.checkUsagePermission();
    //  print('[UsageTrackingService] Usage permission granted? $isGranted');

    if (!(isGranted ?? false)) {
      // print(
      //   '[UsageTrackingService] Opening settings to grant usage permission...',
      // );
      await UsageStats.grantUsagePermission();
    }

    // if (!await Permission.systemAlertWindow.isGranted) {
    //   await Permission.systemAlertWindow.request();
    // }

    // Optional: ignore battery optimization
    if (!await Permission.ignoreBatteryOptimizations.isGranted) {
      await Permission.ignoreBatteryOptimizations.request();
    }
    // Start periodic data collection
    Timer.periodic(const Duration(minutes: 1), (timer) {
      print('[UsageTrackingService] Timer tick: collecting usage data...');
      _collectUsageData();
      //  _startBlockingAppMonitor();
    });

    // Initial data collection
    await _collectUsageData();
    //  _startBlockingAppMonitor();
    // print('[UsageTrackingService] Initial data collection completed.');
  }

  // Future<void> _startBlockingAppMonitor() async {
  //   final blockedBox = await Hive.openBox<BlockedApp>('blockedApps');
  //   final blockedApps = blockedBox.values.map((e) => e.packageName).toList();
  //
  //   Future.doWhile(() async {
  //     await Future.delayed(const Duration(seconds: 10));
  //
  //     final currentApp = await ForegroundDetector.getCurrentForegroundPackage();
  //
  //     if (currentApp != null && blockedApps.contains(currentApp)) {
  //       // Show full-screen PIN overlay
  //       final currentUser = authService.currentUser.value;
  //       if (currentUser?.pinHash != null) {
  //         await _showPinOverlay(currentUser!.pinHash!);
  //       }
  //     }
  //
  //     return true; // loop indefinitely
  //   });
  // }

  Future<void> _showPinOverlay(String savedPinHash) async {
    await Get.dialog(
      WillPopScope(
        onWillPop: () async => false,
        child: Scaffold(
          backgroundColor: Colors.black.withOpacity(0.8),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Enter PIN to unlock",
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  SizedBox(height: 16),
                  TextField(
                    obscureText: true,
                    maxLength: 6,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      counterText: "",
                      hintText: "6-digit PIN",
                      hintStyle: TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey[900],
                    ),
                    onSubmitted: (pin) {
                      // if (DataHelper.sha256Pin(pin) == savedPinHash) {
                      if (pin == savedPinHash) {
                        Get.back(); // remove overlay
                      } else {
                        Get.snackbar(
                          "Error",
                          "Incorrect PIN",
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<Duration> getYesterdayScreenTime() async {
    DateTime now = DateTime.now();

    // Yesterday at 00:00:00
    DateTime startOfYesterday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 1));

    // Yesterday at 23:59:59
    DateTime endOfYesterday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(seconds: 1));

    // Call your existing screen time function
    Duration totalScreenTime = await getTotalScreenTime(
      startOfYesterday,
      endOfYesterday,
    );
    //  _totalYesterdayTime.value = totalScreenTime;
    print("the totoal timeee ${totalScreenTime}");
    return totalScreenTime;
  }

  Future<void> _collectUsageData() async {
    try {
      //      print('[UsageTrackingService] Collecting usage data...');

      DateTime endDate = DateTime.now();
      DateTime startDate = DateTime(endDate.year, endDate.month, endDate.day);

      // print(
      //   '[UsageTrackingService] Collecting usage data... $endDate $startDate',
      // );
      List<UsageInfo> usageStats = await UsageStats.queryUsageStats(
        startDate,
        endDate,
      );

      //print('[UsageTrackingService] ${usageStats.length} apps retrieved.');
      final packageInfo = await PackageInfo.fromPlatform();
      final String myPackageName = packageInfo.packageName;
      _appUsageList.clear();
      Duration totalTime = Duration.zero;
      Set<String> seenPackages = {}; // Track unique package names

      for (var usage in usageStats) {
        String? packageName = usage.packageName;
        if (packageName == null || packageName.isEmpty) continue;

        AppInfo? appInfo;
        try {
          appInfo = await InstalledApps.getAppInfo(packageName);
        } catch (e) {
          // print("App not found: $packageName");
        }
        if (appInfo?.isSystemApp ?? false) {
          // print('[UsageTrackingService] Skipping system app: $packageName');
          continue;
        }
        if (packageName == myPackageName) {
          // print('[UsageTrackingService] Skipping own app: $packageName');
          continue;
        }

        // Skip if already added
        if (seenPackages.contains(packageName)) continue;
        seenPackages.add(packageName);

        String? totalTimeStr = usage.totalTimeInForeground;
        if (totalTimeStr == null || totalTimeStr.isEmpty) continue;

        int totalMs = int.tryParse(totalTimeStr) ?? 0;
        if (totalMs <= 0) continue;

        int firstTs = int.tryParse(usage.firstTimeStamp ?? '0') ?? 0;
        int lastTs = int.tryParse(usage.lastTimeStamp ?? '0') ?? 0;
        int lastUsed = int.tryParse(usage.lastTimeUsed ?? '0') ?? 0;

        Duration appTime = Duration(milliseconds: totalMs);
        totalTime += appTime;

        String appName = appInfo?.name ?? packageName;

        _appUsageList.add(
          AppUsageInfo(
            packageName: packageName,
            totalTimeInForeground: totalMs,
            firstTimeStamp: firstTs,
            lastTimeStamp: lastTs,
            appName: appName,
            lastTimeUsed: lastUsed,
            category: appInfo?.category,
          ),
        );

        print(
          '[UsageTrackingService] $packageName used for ${totalMs ~/ 1000 ~/ 60} minutes',
        );
      }

      _totalScreenTimeToday.value = totalTime;
      _focusTimeToday.value = _getFocusDurationToday(totalTime);
      print(
        '[UsageTrackingService] Total screen time today: ${totalTime.inMinutes} minutes '
        '(from ${_appUsageList.length} unique apps with >0 usage)',
      );
    } catch (e, stack) {
      print('[UsageTrackingService] Error collecting usage data: $e');
      print('Stack: $stack');
    }
  }

  // Future<void> _collectUsageData() async {
  //   try {
  //     print('[UsageTrackingService] Collecting usage data...');
  //
  //     DateTime endDate = DateTime.now();
  //     DateTime startDate = DateTime(endDate.year, endDate.month, endDate.day);
  //
  //     List<UsageInfo> usageStats = await UsageStats.queryUsageStats(
  //       startDate,
  //       endDate,
  //     );
  //
  //     print('[UsageTrackingService] ${usageStats.length} apps retrieved.');
  //
  //     _appUsageList.clear();
  //     Duration totalTime = Duration.zero;
  //
  //     for (var usage in usageStats) {
  //       String? totalTimeStr = usage.totalTimeInForeground;
  //       if (totalTimeStr == null || totalTimeStr.isEmpty) continue;
  //
  //       int totalMs = int.tryParse(totalTimeStr) ?? 0;
  //
  //       // Skip if usage is 0 seconds (or less, though unlikely)
  //       if (totalMs <= 0) continue;
  //
  //       int firstTs = int.tryParse(usage.firstTimeStamp ?? '0') ?? 0;
  //       int lastTs = int.tryParse(usage.lastTimeStamp ?? '0') ?? 0;
  //       int lastUsed = int.tryParse(usage.lastTimeUsed ?? '0') ?? 0;
  //
  //       Duration appTime = Duration(milliseconds: totalMs);
  //       totalTime += appTime;
  //       AppInfo? appInfo;
  //       try {
  //         appInfo = await InstalledApps.getAppInfo(usage.packageName ?? "");
  //       } catch (e) {
  //         print("App not found: ${usage.packageName}");
  //       }
  //
  //       String appName = appInfo?.name ?? (usage.packageName ?? "");
  //       //print("App not found: ${appName} appName");
  //
  //
  //       _appUsageList.add(
  //         AppUsageInfo(
  //           packageName: usage.packageName,
  //           totalTimeInForeground: totalMs,
  //           firstTimeStamp: firstTs,
  //           lastTimeStamp: lastTs,
  //           appName: appName,
  //           lastTimeUsed: lastUsed,
  //           category: appInfo?.category
  //         ),
  //       );
  //
  //       print(
  //         '[UsageTrackingService] ${usage.packageName} used for ${totalMs ~/ 1000 ~/ 60} minutes',
  //       );
  //     }
  //
  //     _totalScreenTimeToday.value = totalTime;
  //     print(
  //       '[UsageTrackingService] Total screen time today: ${totalTime.inMinutes} minutes '
  //       '(from ${_appUsageList.length} apps with >0 usage)',
  //     );
  //   } catch (e, stack) {
  //     print('[UsageTrackingService] Error collecting usage data: $e');
  //     print('Stack: $stack');
  //   }
  // }

  Future<List<AppUsageInfo>> getAppsUsageToday() async {
    await _collectUsageData();
    print(
      '[UsageTrackingService] Returning ${_appUsageList.length} apps usage info.',
    );
    return _appUsageList;
  }

  Future<Map<String, Duration>> getCategoryUsage() async {
    return {};
  }

  Future<int> getTotalLaunchesToday() async {
    print(
      '[UsageTrackingService] Total launches today: ${_appUsageList.length}',
    );
    return _appUsageList.length;
  }

  // Future<Duration> getFocusDuration() async {
  //   print('[UsageTrackingService] Returning placeholder focus duration.');
  //   return const Duration(hours: 2);
  // }

  void updateDailyGoal(Duration newGoal) {
    _dailyGoal.value = newGoal;
    print(
      '[UsageTrackingService] Daily goal updated: ${newGoal.inHours} hours',
    );
  }

  // Helper to get start/end of current week (assuming Monday start - adjust if needed)
  DateTime startOfWeek(DateTime date) {
    final daysToMonday = date.weekday - 1; // Monday = 1
    return DateTime(date.year, date.month, date.day - daysToMonday);
  }

  DateTime _startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  // Fetch aggregated usage for a custom range (used by weekly/monthly)
  Future<Map<String, dynamic>> _getAggregatedUsage(
    DateTime start,
    DateTime end,
  )
  async {
    try {
      List<UsageInfo> stats = await UsageStats.queryUsageStats(start, end);
      final packageInfo = await PackageInfo.fromPlatform();
      final myPackageName = packageInfo.packageName;
      Duration totalTime = Duration.zero;
      int appCountWithUsage = 0;
      AppUsageInfo? mostUsedApp;
      int maxTimeMs = 0;

      for (var usage in stats) {
        String? timeStr = usage.totalTimeInForeground;
        if (timeStr == null || timeStr.isEmpty) continue;

        int ms = int.tryParse(timeStr) ?? 0;
        if (ms <= 0) continue;

        totalTime += Duration(milliseconds: ms);
        appCountWithUsage++;

        if (ms > maxTimeMs) {
          maxTimeMs = ms;
          AppInfo? appInfo;
          try {
            appInfo = await InstalledApps.getAppInfo(usage.packageName ?? "");
          } catch (e) {
            print("App not found: ${usage.packageName}");
          }
          if (appInfo?.isSystemApp ?? false) continue;
          if (appInfo?.packageName == myPackageName) continue;
          String appName = appInfo?.name ?? (usage.packageName ?? "");
          mostUsedApp = AppUsageInfo(
            packageName: usage.packageName,
            totalTimeInForeground: ms,
            appName: appName,
            category: appInfo?.category,
            // ... other fields if needed
          );
        }
      }

      return {
        'totalScreenTime': totalTime,
        'appsWithUsageCount': appCountWithUsage, // proxy for "launches"
        'mostUsedApp': mostUsedApp,
        'rawStats': stats, // if you need full list later
      };
    } catch (e) {
      print('Error aggregating usage for $start to $end: $e');
      return {
        'totalScreenTime': Duration.zero,
        'appsWithUsageCount': 0,
        'mostUsedApp': null,
      };
    }
  }

  // ── Daily (already using today's aggregated data)
  Future<Duration> getTotalScreenTimeForDay([DateTime? specificDay]) async {
    DateTime day = specificDay ?? DateTime.now();
    DateTime start = DateTime(day.year, day.month, day.day);
    DateTime end = start.add(const Duration(days: 1));

    final agg = await _getAggregatedUsage(start, end);
    return agg['totalScreenTime'] as Duration;
  }

  Future<int> getAppLaunchesForDay([DateTime? specificDay]) async {
    // Approximate: number of apps with >0 foreground time
    DateTime day = specificDay ?? DateTime.now();
    DateTime start = DateTime(day.year, day.month, day.day);
    DateTime end = start.add(const Duration(days: 1));

    final agg = await _getAggregatedUsage(start, end);
    return agg['appsWithUsageCount'] as int;
  }

  Future<AppUsageInfo?> getMostUsedAppForDay([DateTime? specificDay]) async {
    DateTime day = specificDay ?? DateTime.now();
    DateTime start = DateTime(day.year, day.month, day.day);
    DateTime end = start.add(const Duration(days: 1));

    final agg = await _getAggregatedUsage(start, end);
    return agg['mostUsedApp'] as AppUsageInfo?;
  }

  // ── Weekly
  Future<Duration> getTotalScreenTimeThisWeek() async {
    DateTime now = DateTime.now();
    DateTime start = startOfWeek(now);
    DateTime end = now.add(const Duration(days: 1)); // up to now

    final agg = await _getAggregatedUsage(start, end);
    return agg['totalScreenTime'] as Duration;
  }

  Future<Duration> getAverageDailyScreenTimeThisWeek() async {
    Duration total = await getTotalScreenTimeThisWeek();
    int daysPassed =
        DateTime.now().difference(startOfWeek(DateTime.now())).inDays + 1;
    if (daysPassed == 0) return Duration.zero;
    return total ~/ daysPassed;
  }

  // ── Monthly
  Future<Duration> getTotalScreenTimeThisMonth() async {
    DateTime now = DateTime.now();
    DateTime start = _startOfMonth(now);
    DateTime end = now.add(const Duration(days: 1));

    final agg = await _getAggregatedUsage(start, end);
    return agg['totalScreenTime'] as Duration;
  }

  Future<Duration> getAverageDailyScreenTimeThisMonth() async {
    Duration total = await getTotalScreenTimeThisMonth();
    int daysPassed = DateTime.now().day;
    if (daysPassed == 0) return Duration.zero;
    return total ~/ daysPassed;
  }

  // Placeholder for focus duration (you can improve with logic later, e.g. total - social time)
  // Future<Duration> getFocusDurationToday() async {
  //   // For now: placeholder as before
  //   return const Duration(hours: 2);
  //   // Real version could subtract social/entertainment time once you have categories
  // }
  Duration _getFocusDurationToday(Duration totalTime) {
    Duration distractingTime = Duration.zero;

    final distractingCategories = [
      'SOCIAL',
      'GAME',
      'ENTERTAINMENT',
      'VIDEO',
      'STREAMING',
    ];

    for (var app in _appUsageList) {
      final category = (app.category?.name ?? "UNKNOWN").toUpperCase();
      final duration = Duration(milliseconds: app.totalTimeInForeground ?? 0);

      if (distractingCategories.contains(category)) {
        distractingTime += duration;
      } else {
        print('[UsageTrackingService] hi ${app.appName} ${category}');
      }
    }

    var focusTime = totalTime - distractingTime;
    if (focusTime.inMilliseconds < 0 ||
        focusTime.inMilliseconds > totalTime.inMilliseconds) {
      focusTime = Duration.zero;
    }

    print(
      '[UsageTrackingService] Total: ${totalTime.inHours}h, Focus: ${focusTime.inHours}h',
    );
    return focusTime;
  }

  Future<Duration> getFocusDurationYesterday() async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return await _getFocusDurationForDay(yesterday);
  }

  /// Get focus duration for a specific day
  Future<Duration> getFocusDurationForDay(DateTime day) async {
    return await _getFocusDurationForDay(day);
  }

  Future<Duration> _getFocusDurationForDay(DateTime day) async {
    DateTime start = DateTime(day.year, day.month, day.day);
    DateTime end = start.add(const Duration(days: 1));

    final stats = await UsageStats.queryUsageStats(start, end);

    final packageInfo = await PackageInfo.fromPlatform();
    final myPackageName = packageInfo.packageName;

    Duration totalTime = Duration.zero;
    Duration distractingTime = Duration.zero;

    final distractingCategories = [
      'SOCIAL',
      'GAME',
      'ENTERTAINMENT',
      'VIDEO',
      'STREAMING',
    ];

    for (var usage in stats) {
      final packageName = usage.packageName;
      if (packageName == null || packageName.isEmpty) continue;

      // Skip own app
      if (packageName == myPackageName) continue;

      final msStr = usage.totalTimeInForeground;
      if (msStr == null || msStr.isEmpty) continue;

      final ms = int.tryParse(msStr) ?? 0;
      if (ms <= 0) continue;

      AppInfo? appInfo;
      try {
        appInfo = await InstalledApps.getAppInfo(packageName);
      } catch (_) {
        continue;
      }

      if (appInfo?.isSystemApp ?? false) continue;

      final duration = Duration(milliseconds: ms);
      totalTime += duration;

      final category = (appInfo?.category.name ?? "UNKNOWN").toUpperCase();

      if (distractingCategories.contains(category)) {
        distractingTime += duration;
      }
    }

    Duration focusTime = totalTime - distractingTime;

    if (focusTime.inMilliseconds < 0) {
      focusTime = Duration.zero;
    }

    return focusTime;
  }

  // Helper: Start of previous week
  DateTime startOfPreviousWeek(DateTime date) {
    return startOfWeek(date.subtract(const Duration(days: 7)));
  }

  // Helper: Start of previous month
  DateTime _startOfPreviousMonth(DateTime date) {
    final prev = DateTime(date.year, date.month - 1, 1);
    return prev;
  }

  // Get daily screen time for the last 7 days (week chart data)
  Future<List<double>> getWeeklyDailyScreenTimes() async {
    final now = DateTime.now();
    final startOfWeeks = startOfWeek(now);

    List<double> dailyHours = List.filled(7, 0.0); // Mon → Sun

    for (int i = 0; i < 7; i++) {
      final dayStart = startOfWeeks.add(Duration(days: i));
      final dayEnd = dayStart.add(const Duration(days: 1));

      final stats = await UsageStats.queryUsageStats(dayStart, dayEnd);

      Duration total = Duration.zero;
      for (var usage in stats) {
        final msStr = usage.totalTimeInForeground;
        if (msStr != null && msStr.isNotEmpty) {
          final ms = int.tryParse(msStr) ?? 0;
          if (ms > 0) total += Duration(milliseconds: ms);
        }
      }

      dailyHours[i] = total.inMinutes / 60.0; // as decimal hours
    }

    return dailyHours;
  }

  // Get total screen time for a range (used for comparisons)
  // Future<Duration> getTotalScreenTime(DateTime start, DateTime end) async {
  //   final stats = await UsageStats.queryUsageStats(start, end);
  //   Duration total = Duration.zero;
  //   for (var usage in stats) {
  //     final msStr = usage.totalTimeInForeground;
  //     if (msStr != null && msStr.isNotEmpty) {
  //       final ms = int.tryParse(msStr) ?? 0;
  //       if (ms > 0) total += Duration(milliseconds: ms);
  //     }
  //   }
  //   return total;
  // }

  Map<String, AppInfo> _appInfoCache = {};

  Future<Duration> getTotalScreenTime(DateTime start, DateTime end) async {
    var myPackageName = "";

    final packageInfo = await PackageInfo.fromPlatform();
    myPackageName = packageInfo.packageName;

    final stats = await UsageStats.queryUsageStats(start, end);

    Duration total = Duration.zero;

    for (var usage in stats) {
      final packageName = usage.packageName;
      if (packageName == null || packageName.isEmpty) continue;

      // 🚀 Use cached info if available
      AppInfo? appInfo = _appInfoCache[packageName];
      if (appInfo == null) {
        try {
          appInfo = await InstalledApps.getAppInfo(packageName);
          if (appInfo != null) {
            _appInfoCache[packageName] = appInfo;
          } else {
            continue;
          }
          // _appInfoCache[packageName] = appInfo != null ? appInfo : continue;
        } catch (_) {
          continue; // skip if not found
        }
      }

      // Skip system apps
      if (appInfo.isSystemApp) continue;

      // Skip your own app
      if (packageName == myPackageName) continue;

      final msStr = usage.totalTimeInForeground;
      if (msStr != null && msStr.isNotEmpty) {
        final ms = int.tryParse(msStr) ?? 0;
        if (ms > 0) total += Duration(milliseconds: ms);
      }
    }

    return total;
  }

  Future<Map<String, dynamic>> getWeeklySummary() async {
    final now = DateTime.now();
    final start = startOfWeek(now);
    final end = now.add(const Duration(days: 1)); // up to now

    final total = await getTotalScreenTime(start, end);
    final daysPassed = now.difference(start).inDays + 1;
    final avgDaily = daysPassed > 0 ? total.inMinutes / 60.0 / daysPassed : 0.0;

    return {
      'totalHours': total.inMinutes / 60.0,
      'averageDailyHours': avgDaily,
    };
  }

  // Monthly insights data
  Future<List<String>> getMonthlyInsights() async {
    final now = DateTime.now();
    final thisMonthStart = _startOfMonth(now);
    final thisMonthEnd = now.add(const Duration(days: 1));

    final prevMonthStart = _startOfPreviousMonth(now);
    final prevMonthEnd = thisMonthStart; // end of prev = start of this

    final thisMonthTotal = await getTotalScreenTime(
      thisMonthStart,
      thisMonthEnd,
    );
    final prevMonthTotal = await getTotalScreenTime(
      prevMonthStart,
      prevMonthEnd,
    );

    final percentChange = prevMonthTotal.inMinutes > 0
        ? ((thisMonthTotal.inMinutes - prevMonthTotal.inMinutes) /
              prevMonthTotal.inMinutes *
              100)
        : 0.0;

    final changeText = percentChange > 0
        ? 'increased by ${percentChange.toStringAsFixed(0)}%'
        : 'decreased by ${(-percentChange).toStringAsFixed(0)}%';

    // Placeholder for other insights (expand later with real logic)
    return [
      'Your screen time $changeText compared to last month.',
      'Most productive hours: 9 AM - 12 PM',
      // TODO: real calculation from events
      'Social media usage peaks on weekends.',
      // TODO: real category + day analysis
      'You spent 20% more time on entertainment apps.',
      // TODO: real category comparison
    ];
  }
}
