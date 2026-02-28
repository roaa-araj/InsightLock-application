import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../usage_monitoring/controllers/usage_controller.dart';
import '../../../models/usage_models.dart';

class ReportsPage extends StatelessWidget {
  ReportsPage({super.key});

  final controller = Get.find<UsageController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usage Reports')),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Daily'),
                Tab(text: 'Weekly'),
                Tab(text: 'Monthly'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildDailyReport(),
                  _buildWeeklyReport(),
                  _buildMonthlyReport(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyReport() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Today',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () {
                  // TODO: Show date picker
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Summary cards
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'Total Screen Time',
                    '${controller.totalScreenTimeToday.value.inHours}h '
                        '${controller.totalScreenTimeToday.value.inMinutes % 60}m',
                    Icons.access_time,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                FutureBuilder<int>(
                  future: controller.appLaunchesToday,
                  builder: (context, snapshot) {
                    final launches = snapshot.data ?? 0;
                    return Expanded(
                      child: _buildSummaryCard(
                        'App Launches',
                        '$launches',
                        Icons.launch,
                        Colors.green,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          FutureBuilder<AppUsageInfo?>(
            future: controller.mostUsedAppToday,
            builder: (context, snapshot) {
              final app = snapshot.data;
              final time = app != null
                  ? '${(app.totalTimeInForeground! ~/ 3600000)}h ${(app.totalTimeInForeground! % 3600000 ~/ 60000)}m'
                  : 'N/A';
              return Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'Most Used App',
                      app?.packageName?.split('.').last ?? 'N/A',
                      Icons.star,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Expanded(
                  //   child: FutureBuilder<Duration>(
                  //     future: controller.focusDurationToday,
                  //     builder: (context, focusSnap) {
                  //       final focus = focusSnap.data ?? Duration.zero;
                  //       return _buildSummaryCard(
                  //         'Focus Time',
                  //         '${focus.inHours}h ${focus.inMinutes % 60}m',
                  //         Icons.filter_center_focus,
                  //         Colors.purple,
                  //       );
                  //     },
                  //   ),
                  // ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // Category breakdown
          const Text(
            'Usage by Category',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildCategoryChart(),

          const SizedBox(height: 24),

          // Top apps
          const Text(
            'Top Apps',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildTopAppsList(),
        ],
      ),
    );
  }

  Widget _buildWeeklyReport() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This Week',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // Weekly summary – now dynamic
          FutureBuilder<Map<String, dynamic>>(
            future: controller.weeklySummary,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.hasError) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Unable to load weekly summary'),
                  ),
                );
              }

              final data = snapshot.data!;
              final totalHours = data['totalHours'] as double? ?? 0.0;
              final avgDailyHours = data['averageDailyHours'] as double? ?? 0.0;

              final totalH = totalHours.floor();
              final totalM = ((totalHours - totalH) * 60).round();
              final avgH = avgDailyHours.floor();
              final avgM = ((avgDailyHours - avgH) * 60).round();

              // Placeholder trend – improve later with real comparison
            //  final trendPercent =
              //    controller.scoreTrend * 100; // from your existing getter
            //  final trendSign = trendPercent >= 0 ? '+' : '';
            //  final trendColor = trendPercent >= 0 ? Colors.green : Colors.red;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Average Daily Screen Time'),
                          Text('${avgH}h ${avgM}m'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Screen Time'),
                          Text('${totalH}h ${totalM}m'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Wellbeing Score Trend'),
                          FutureBuilder<double>(
                            future: controller.scoreTrend,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Text('...');
                              }
                              if (!snapshot.hasData || snapshot.hasError) {
                                return const Text('- %');
                              }

                              final trend = snapshot.data!;               // e.g. -0.20 = -20% (good), +0.15 = +15% (bad)
                              final percent = (trend * 100).toStringAsFixed(0);

                              // Lower screen time = positive wellbeing trend
                              final isGood = trend < 0;                   // negative change = good
                              final displaySign = trend < 0 ? '' : '+';   // show + only when increased (bad)
                              final displayPercent = trend < 0 ? percent.substring(1) : percent; // remove - sign for display

                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$displaySign$displayPercent%',
                                    style: TextStyle(
                                      color: isGood ? Colors.green : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Icon(
                                    isGood ? Icons.trending_down : Icons.trending_up,
                                    color: isGood ? Colors.green : Colors.red,
                                    size: 20,
                                  ),
                                ],
                              );
                            },
                          )
                  ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          // Weekly chart – already dynamic in your previous version
          const Text(
            'Daily Screen Time',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildWeeklyChart(),
        ],
      ),
    );
  }

  Widget _buildMonthlyReport() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This Month',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // Monthly summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Average Daily Screen Time'),
                      const Text('4h 22m'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Screen Time'),
                      const Text('135h 30m'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Most Productive Day'),
                      const Text('Wednesday'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Monthly insights
          const Text(
            'Monthly Insights',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildMonthlyInsights(),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart() {
    // Mock data for category breakdown
    final categories = {
      'Social Media': 0.35,
      'Productivity': 0.25,
      'Entertainment': 0.20,
      'Gaming': 0.15,
      'Other': 0.05,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: categories.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(flex: 2, child: Text(entry.key)),
                  Expanded(
                    flex: 3,
                    child: LinearProgressIndicator(
                      value: entry.value,
                      backgroundColor: Colors.grey[300],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${(entry.value * 100).toStringAsFixed(0)}%'),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTopAppsList() {
    final topApps = controller.topApps.take(5).toList();

    if (topApps.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No app usage data available'),
        ),
      );
    }

    return Column(
      children: topApps.map((app) {
        final duration = Duration(milliseconds: app.totalTimeInForeground ?? 0);
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.android, size: 40),
            title: Text(app.packageName ?? 'Unknown App'),
            subtitle: Text(
              '${duration.inHours}h ${duration.inMinutes.remainder(60)}m',
            ),
            trailing: Text(
              '${((app.totalTimeInForeground ?? 0) / (controller.totalScreenTimeToday.value.inMilliseconds == 0 ? 1 : controller.totalScreenTimeToday.value.inMilliseconds) * 100).toStringAsFixed(1)}%',
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeeklyChart() {
    return FutureBuilder<List<double>>(
      future: controller.weeklyDailyScreenTimes,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final dailyTimes = snapshot.data!;
        final maxHours = dailyTimes.isNotEmpty
            ? dailyTimes.reduce((a, b) => a > b ? a : b).ceilToDouble() + 1
            : 6.0;

        final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: dailyTimes.length,
                itemBuilder: (context, index) {
                  final hours = dailyTimes[index];
                  final day = days[index % 7]; // safe

                  return Container(
                    width: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        Text(day, style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Container(
                            width: 30,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: maxHours > 0 ? hours / maxHours : 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${hours.toStringAsFixed(1)}h',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMonthlyInsights() {
    return FutureBuilder<List<String>>(
      future: controller.monthlyInsights,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final insights = snapshot.data!;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: insights.map((insight) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lightbulb,
                        color: Colors.amber,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(insight)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
