import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import 'package:phone_adiction_application/features/usage_monitoring/controllers/usage_controller.dart';
import 'package:phone_adiction_application/models/usage_models.dart';
import 'package:phone_adiction_application/services/ai_behavior_service.dart';
import 'package:phone_adiction_application/services/ai_insights_service.dart';

import '../../main_pages/widgets/custom_app_bar.dart';

class EnhancedReportsPage extends StatelessWidget {
  const EnhancedReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'Detailed Reports',
        // actions: [
        //   IconButton(
        //     icon: Icon(Icons.share, color: Colors.grey.shade900),
        //     onPressed: () => _exportReport(),
        //   ),
        // ],
      ),

      body: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              child: const TabBar(
                labelColor: Colors.blue,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.blue,
                tabs: [
                  Tab(icon: Icon(Icons.today), text: 'Daily'),
                  Tab(icon: Icon(Icons.view_week), text: 'Weekly'),
                  Tab(icon: Icon(Icons.calendar_month), text: 'Monthly'),
                  Tab(icon: Icon(Icons.psychology), text: 'AI Analysis'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildDailyReport(),
                  _buildWeeklyReport(),
                  _buildMonthlyReport(),
                  _buildAIAnalysisReport(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyReport() {
    final UsageController controller = Get.find<UsageController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Header
          _buildDateHeader('Today\'s Report', DateTime.now()),
          const SizedBox(height: 20),

          // Key Metrics Grid
          Obx(() => _buildKeyMetricsGrid(controller)),
          const SizedBox(height: 20),

          // Screen Time Breakdown Chart
          _buildScreenTimeBreakdownChart(controller),
          const SizedBox(height: 20),

          // Hourly Usage Pattern
          _buildHourlyUsageChart(),
          const SizedBox(height: 20),

          // App Category Analysis
          _buildAppCategoryChart(controller),
          const SizedBox(height: 20),

          // Daily Insights
          _buildDailyInsights(),
        ],
      ),
    );
  }

  Widget _buildWeeklyReport() {
    final UsageController controller = Get.find<UsageController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDateHeader('This Week\'s Report', DateTime.now()),
          const SizedBox(height: 20),

          // Weekly Summary Cards
          _buildWeeklySummaryCards(controller),
          const SizedBox(height: 20),

          // Weekly Trend Chart
          _buildWeeklyTrendChart(),
          const SizedBox(height: 20),

          // Weekly App Usage Comparison
          _buildWeeklyAppComparison(),
          const SizedBox(height: 20),

          // Focus vs Distraction Analysis (Weekly)
          //_buildWeeklyFocusAnalysisChart(),
         // const SizedBox(height: 20),

          // Behavior Pattern Analysis
          _buildWeeklyBehaviorAnalysis(),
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
          _buildDateHeader('Monthly Overview', DateTime.now()),
          const SizedBox(height: 20),

          // Monthly Progress Chart
          _buildMonthlyProgressChart(),
          const SizedBox(height: 20),

          // Monthly Heatmap
          // _buildMonthlyHeatmap(),
          // const SizedBox(height: 20),

          // Long-term Trends
          _buildLongTermTrends(),
        ],
      ),
    );
  }

  Widget _buildAIAnalysisReport() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDateHeader('AI Behavior Analysis', DateTime.now()),
          const SizedBox(height: 20),

          // Behavior Classification Timeline
          _buildBehaviorTimelineChart(),
          const SizedBox(height: 20),

          // Risk Score Trends
          _buildRiskScoreChart(),
          const SizedBox(height: 20),

          // Pattern Recognition Results
          // _buildPatternRecognitionResults(),
          // const SizedBox(height: 20),

          // AI Recommendations
          _buildAIRecommendations(),
        ],
      ),
    );
  }

  Widget _buildDateHeader(String title, DateTime date) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                DateFormat('EEEE, MMMM d, y').format(date),
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ],
          ),
          Icon(Icons.calendar_today, color: Colors.blue[600]),
        ],
      ),
    );
  }

  Widget _buildKeyMetricsGrid(UsageController controller) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        FutureBuilder<String>(
          future: controller.getScreenTimeTrend(controller),
          builder: (context, snapshot) {
            final trend = snapshot.data ?? '';
            return _buildMetricCard(
              'Screen Time',
              '${controller.totalScreenTimeToday.value.inHours}h ${controller.totalScreenTimeToday.value.inMinutes.remainder(60)}m',
              Icons.smartphone,
              Colors.blue,
              trend,
            );
          },
        ),
        _buildMetricCard(
          'App Opens',
          '${controller.appLaunches.value}',
          Icons.launch,
          Colors.green,
          controller.appLaunchesTrend.value,
          //'-5% vs yesterday',
        ),

        Obx(
          () => _buildMetricCard(
            'Focus Time',
            '${controller.focusDurationToday.value.inHours}h ${controller.focusDurationToday.value.inMinutes.remainder(60)}m',
            Icons.psychology,
            Colors.purple,
            controller.focusTrend.value,
            // '+8% vs yesterday',
          ),
        ),
        FutureBuilder<String>(
          future: Future.wait([
            controller.calculateWellbeingScore(),
            controller.getWellbeingScoreTrend(),
          ]).then((results) => '${results[0]}|${results[1]}'),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return _buildMetricCard(
                'Wellbeing Score',
                '...',
                Icons.favorite,
                Colors.red,
                '...',
              );
            }
            final parts = snapshot.data!.split('|');
            final score = parts[0];
            final trend = parts.length > 1 ? parts[1] : 'N/A';
            return _buildMetricCard(
              'Wellbeing Score',
              score,
              Icons.favorite,
              Colors.red,
              trend,
            );
          },
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String trend,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  trend,
                  style: TextStyle(
                    fontSize: 10,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenTimeBreakdownChart(UsageController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Screen Time Breakdown',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: Obx(() {
              final topApps = controller.topApps.take(5).toList();
              final chartData = topApps
                  .map(
                    (app) => ChartData(
                      app.packageName?.split('.').last ?? 'Unknown',
                      (app.totalTimeInForeground ?? 0) /
                          (1000 * 60), // Convert to minutes
                    ),
                  )
                  .toList();

              return SfCircularChart(
                legend: const Legend(
                  isVisible: true,
                  position: LegendPosition.right,
                ),
                series: <CircularSeries>[
                  DoughnutSeries<ChartData, String>(
                    dataSource: chartData,
                    xValueMapper: (ChartData data, _) => data.x,
                    yValueMapper: (ChartData data, _) => data.y,
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      labelPosition: ChartDataLabelPosition.outside,
                    ),
                    enableTooltip: true,
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHourlyUsageChart() {
    final UsageController controller = Get.find<UsageController>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hourly Usage Pattern',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: FutureBuilder<List<HourlyData>>(
              future: controller.getHourlyUsagePattern(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No hourly data available'),
                  );
                }
                
                final hourlyData = snapshot.data!;
                
                return SfCartesianChart(
                  primaryXAxis: const CategoryAxis(
                    labelRotation: -45,
                    labelStyle: TextStyle(fontSize: 10),
                  ),
                  primaryYAxis: const NumericAxis(
                    title: AxisTitle(text: 'Minutes'),
                  ),
                  series: <CartesianSeries<HourlyData, String>>[
                    ColumnSeries<HourlyData, String>(
                      dataSource: hourlyData,
                      xValueMapper: (HourlyData data, _) => data.hour,
                      yValueMapper: (HourlyData data, _) => data.usage,
                      color: Colors.blue,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppCategoryChart(UsageController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'App Category Usage',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: FutureBuilder<List<CategoryData>>(
              future: controller.getAppCategoryUsage(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No category data available'),
                  );
                }
                
                final categoryData = snapshot.data!;
                
                return SfCartesianChart(
                  primaryXAxis: const CategoryAxis(
                    labelRotation: -45,
                    labelStyle: TextStyle(fontSize: 10),
                  ),
                  primaryYAxis: const NumericAxis(
                    title: AxisTitle(text: 'Hours'),
                  ),
                  series: <CartesianSeries<CategoryData, String>>[
                    BarSeries<CategoryData, String>(
                      dataSource: categoryData,
                      xValueMapper: (CategoryData data, _) => data.category,
                      yValueMapper: (CategoryData data, _) => data.time,
                      color: Colors.orange,
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(4),
                      ),
                      dataLabelSettings: const DataLabelSettings(
                        isVisible: true,
                        labelAlignment: ChartDataLabelAlignment.outer,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildWeeklyFocusAnalysisChart() {
  //   final UsageController controller = Get.find<UsageController>();
  //
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(12),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.grey.withOpacity(0.1),
  //           spreadRadius: 1,
  //           blurRadius: 4,
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Text(
  //           'Weekly Focus vs Distraction Analysis',
  //           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //         ),
  //         const SizedBox(height: 16),
  //         SizedBox(
  //           height: 200,
  //           child: FutureBuilder<List<FocusData>>(
  //             future: controller.getWeeklyFocusVsDistractionData(),
  //             builder: (context, snapshot) {
  //               if (!snapshot.hasData || snapshot.data!.isEmpty) {
  //                 return const Center(
  //                   child: Text('No weekly focus data available'),
  //                 );
  //               }
  //
  //               final focusData = snapshot.data!;
  //
  //               return SfCircularChart(
  //                 legend: const Legend(
  //                   isVisible: true,
  //                   position: LegendPosition.bottom,
  //                 ),
  //                 series: <CircularSeries<FocusData, String>>[
  //                   PieSeries<FocusData, String>(
  //                     dataSource: focusData,
  //                     xValueMapper: (FocusData data, _) => data.type,
  //                     yValueMapper: (FocusData data, _) => data.percentage,
  //                     pointColorMapper: (FocusData data, _) {
  //                       return data.type == 'Focus'
  //                           ? Colors.green
  //                           : Colors.orange;
  //                     },
  //                     dataLabelSettings: const DataLabelSettings(
  //                       isVisible: true,
  //                       labelPosition: ChartDataLabelPosition.outside,
  //                     ),
  //                     enableTooltip: true,
  //                   ),
  //                 ],
  //               );
  //             },
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildDailyInsights() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: Colors.amber),
              const SizedBox(width: 8),
              const Text(
                'Daily Insights',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInsightItem(
            'Peak Usage Time',
            'Your heaviest usage was between 8-10 PM, mostly on social media apps.',
            Icons.schedule,
          ),
          const SizedBox(height: 12),
          _buildInsightItem(
            'Focus Sessions',
            'You had 3 productive focus sessions lasting over 30 minutes each.',
            Icons.psychology,
          ),
          const SizedBox(height: 12),
          _buildInsightItem(
            'Improvement Opportunity',
            'Consider setting app limits for evening hours to improve sleep quality.',
            Icons.trending_up,
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySummaryCards(UsageController controller) {
    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        controller.totalScreenTimeThisWeek,
        controller.getWeeklyAverageDailyScreenTime(),
      ]),
      builder: (context, snapshot) {
        final weekTotal = snapshot.data?[0] as Duration?;
        final weekAvg = snapshot.data?[1] as String? ?? '0h 0m/day';
        
        return Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Weekly Average',
                weekAvg,
                Icons.timeline,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSummaryCard(
                'Week Total',
                '${(weekTotal?.inHours ?? 0)}h ${(weekTotal?.inMinutes.remainder(60) ?? 0)}m',
                Icons.calendar_view_week,
                Colors.green,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWeeklyTrendChart() {
    final UsageController controller = Get.find<UsageController>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Usage Trend',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: FutureBuilder<List<WeeklyData>>(
              future: controller.getWeeklyTrendData(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No weekly data available'),
                  );
                }
                
                final weeklyData = snapshot.data!;
                
                return SfCartesianChart(
                  primaryXAxis: const CategoryAxis(),
                  primaryYAxis: const NumericAxis(
                    title: AxisTitle(text: 'Hours'),
                  ),
                  series: <CartesianSeries<WeeklyData, String>>[
                    LineSeries<WeeklyData, String>(
                      dataSource: weeklyData,
                      xValueMapper: (WeeklyData data, _) => data.day,
                      yValueMapper: (WeeklyData data, _) => data.hours,
                      color: Colors.blue,
                      width: 3,
                      markerSettings: const MarkerSettings(isVisible: true),
                      dataLabelSettings: const DataLabelSettings(
                        isVisible: true,
                        labelAlignment: ChartDataLabelAlignment.top,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyAppComparison() {
    final UsageController controller = Get.find<UsageController>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly App Comparison',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: FutureBuilder<List<AppComparisonData>>(
              future: controller.getWeeklyAppComparison(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No app comparison data available'),
                  );
                }
                
                final comparisonData = snapshot.data!;
                
                return SfCartesianChart(
                  primaryXAxis: const CategoryAxis(
                    labelRotation: -45,
                    labelStyle: TextStyle(fontSize: 10),
                  ),
                  primaryYAxis: const NumericAxis(
                    title: AxisTitle(text: 'Hours'),
                  ),
                  legend: const Legend(
                    isVisible: true,
                    position: LegendPosition.bottom,
                  ),
                  series: <CartesianSeries<AppComparisonData, String>>[
                    ColumnSeries<AppComparisonData, String>(
                      name: 'This Week',
                      dataSource: comparisonData,
                      xValueMapper: (AppComparisonData data, _) => data.app,
                      yValueMapper: (AppComparisonData data, _) => data.thisWeek,
                      color: Colors.blue,
                    ),
                    ColumnSeries<AppComparisonData, String>(
                      name: 'Last Week',
                      dataSource: comparisonData,
                      xValueMapper: (AppComparisonData data, _) => data.app,
                      yValueMapper: (AppComparisonData data, _) => data.lastWeek,
                      color: Colors.grey,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyBehaviorAnalysis() {
    final UsageController controller = Get.find<UsageController>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Behavior Patterns',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          FutureBuilder<Map<String, String>>(
            future: controller.getWeeklyBehaviorPatterns(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              
              final patterns = snapshot.data!;
              
              return Column(
                children: [
                  _buildBehaviorRow(
                    'Most Productive Day',
                    patterns['Most Productive Day'] ?? 'N/A',
                    Icons.trending_up,
                    Colors.green,
                  ),
                  _buildBehaviorRow(
                    'Highest Usage Day',
                    patterns['Highest Usage Day'] ?? 'N/A',
                    Icons.smartphone,
                    Colors.orange,
                  ),
                  _buildBehaviorRow(
                    'Best Focus Day',
                    patterns['Best Focus Day'] ?? 'N/A',
                    Icons.psychology,
                    Colors.purple,
                  ),
                  _buildBehaviorRow(
                    'Most Distracting App',
                    patterns['Most Distracting App'] ?? 'N/A',
                    Icons.warning,
                    Colors.red,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyProgressChart() {
    final UsageController controller = Get.find<UsageController>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Usage Progress',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: FutureBuilder<List<MonthlyData>>(
              future: controller.getMonthlyProgressData(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No monthly data available'),
                  );
                }
                
                final monthlyData = snapshot.data!;
                
                return SfCartesianChart(
                  primaryXAxis: const NumericAxis(
                    title: AxisTitle(text: 'Day of Month'),
                  ),
                  primaryYAxis: const NumericAxis(
                    title: AxisTitle(text: 'Min'),
                  ),
                  series: <CartesianSeries<MonthlyData, int>>[
                    LineSeries<MonthlyData, int>(
                      dataSource: monthlyData,
                      xValueMapper: (MonthlyData data, _) => data.day,
                      yValueMapper: (MonthlyData data, _) => data.usage,
                      color: Colors.blue,
                      width: 3,
                      markerSettings: const MarkerSettings(isVisible: true),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildMonthlyHeatmap() {
  //   final UsageController controller = Get.find<UsageController>();
  //
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(12),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.grey.withOpacity(0.1),
  //           spreadRadius: 1,
  //           blurRadius: 4,
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Text(
  //           'Usage Intensity Heatmap',
  //           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //         ),
  //         const SizedBox(height: 16),
  //         FutureBuilder<List<HeatmapData>>(
  //           future: controller.getUsageIntensityHeatmap(),
  //           builder: (context, snapshot) {
  //             if (!snapshot.hasData || snapshot.data!.isEmpty) {
  //               return const SizedBox(
  //                 height: 200,
  //                 child: Center(
  //                   child: Text('No heatmap data available'),
  //                 ),
  //               );
  //             }
  //
  //             final heatmapData = snapshot.data!;
  //
  //             // Create a simple grid representation
  //             return SizedBox(
  //               height: 200,
  //               child: GridView.builder(
  //                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //                   crossAxisCount: 7,
  //                   childAspectRatio: 1,
  //                   crossAxisSpacing: 2,
  //                   mainAxisSpacing: 2,
  //                 ),
  //                 itemCount: heatmapData.length > 168 ? 168 : heatmapData.length,
  //                 itemBuilder: (context, index) {
  //                   final data = heatmapData[index];
  //                   final intensity = data.intensity;
  //                   final color = intensity > 60
  //                       ? Colors.red.withOpacity(0.8)
  //                       : intensity > 30
  //                           ? Colors.orange.withOpacity(0.6)
  //                           : intensity > 10
  //                               ? Colors.yellow.withOpacity(0.4)
  //                               : Colors.green.withOpacity(0.2);
  //
  //                   return Container(
  //                     decoration: BoxDecoration(
  //                       color: color,
  //                       borderRadius: BorderRadius.circular(2),
  //                     ),
  //                   );
  //                 },
  //               ),
  //             );
  //           },
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildLongTermTrends() {
    final UsageController controller = Get.find<UsageController>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Long-term Trends',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          FutureBuilder<Map<String, Map<String, dynamic>>>(
            future: controller.getLongTermTrends(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              
              final trends = snapshot.data!;
              
              return Column(
                children: [
                  _buildTrendItem(
                    'Weekly Average',
                    trends['Weekly Average']?['text'] ?? 'N/A',
                    trends['Weekly Average']?['isPositive'] ?? false,
                  ),
                  _buildTrendItem(
                    'Focus Sessions',
                    trends['Focus Sessions']?['text'] ?? 'N/A',
                    trends['Focus Sessions']?['isPositive'] ?? false,
                  ),
                  _buildTrendItem(
                    'App Switches',
                    trends['App Switches']?['text'] ?? 'N/A',
                    trends['App Switches']?['isPositive'] ?? false,
                  ),
                  _buildTrendItem(
                    'Night Usage',
                    trends['Night Usage']?['text'] ?? 'N/A',
                    trends['Night Usage']?['isPositive'] ?? false,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBehaviorTimelineChart() {
    final UsageController controller = Get.find<UsageController>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Behavior Classification Timeline',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: FutureBuilder<List<BehaviorData>>(
              future: controller.getBehaviorClassificationTimeline(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                
                final behaviorData = snapshot.data!;
                
                return SfCartesianChart(
                  primaryXAxis: const CategoryAxis(
                    labelStyle: TextStyle(fontSize: 10),
                  ),
                  primaryYAxis: const NumericAxis(
                    title: AxisTitle(text: 'Percentage'),
                    minimum: 0,
                    maximum: 100,
                  ),
                  legend: const Legend(
                    isVisible: true,
                    position: LegendPosition.bottom,
                  ),
                  tooltipBehavior: TooltipBehavior(enable: true),
                  series: <CartesianSeries<BehaviorData, String>>[
                    StackedColumnSeries<BehaviorData, String>(
                      name: 'Productive',
                      dataSource: behaviorData,
                      xValueMapper: (BehaviorData data, _) => data.day,
                      yValueMapper: (BehaviorData data, _) => data.productive,
                      color: Colors.green,
                    ),
                    StackedColumnSeries<BehaviorData, String>(
                      name: 'Neutral',
                      dataSource: behaviorData,
                      xValueMapper: (BehaviorData data, _) => data.day,
                      yValueMapper: (BehaviorData data, _) => data.neutral,
                      color: Colors.orange,
                    ),
                    StackedColumnSeries<BehaviorData, String>(
                      name: 'Risky',
                      dataSource: behaviorData,
                      xValueMapper: (BehaviorData data, _) => data.day,
                      yValueMapper: (BehaviorData data, _) => data.risky,
                      color: Colors.red,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskScoreChart() {
    final UsageController controller = Get.find<UsageController>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Risk Score Trends',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: FutureBuilder<List<RiskData>>(
              future: controller.getRiskScoreTrends(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                
                final riskData = snapshot.data!;
                
                return SfCartesianChart(
                  primaryXAxis: const CategoryAxis(
                    labelStyle: TextStyle(fontSize: 10),
                  ),
                  primaryYAxis: const NumericAxis(
                    title: AxisTitle(text: 'Risk Score'),
                    minimum: 0,
                    maximum: 1,
                  ),
                  tooltipBehavior: TooltipBehavior(enable: true),
                  series: <CartesianSeries<RiskData, String>>[
                    LineSeries<RiskData, String>(
                      dataSource: riskData,
                      xValueMapper: (RiskData data, _) => data.day,
                      yValueMapper: (RiskData data, _) => data.score,
                      color: Colors.red,
                      width: 3,
                      markerSettings: const MarkerSettings(
                        isVisible: true,
                        shape: DataMarkerType.circle,
                        height: 8,
                        width: 8,
                      ),
                      dataLabelSettings: const DataLabelSettings(
                        isVisible: true,
                        labelAlignment: ChartDataLabelAlignment.top,
                      ),
                    ),
                    // Add a threshold line at 0.7 (high risk)
                    LineSeries<RiskData, String>(
                      name: 'High Risk Threshold',
                      dataSource: riskData.map((d) => RiskData(d.day, 0.7)).toList(),
                      xValueMapper: (RiskData data, _) => data.day,
                      yValueMapper: (RiskData data, _) => data.score,
                      color: Colors.orange.withOpacity(0.3),
                      width: 2,
                      dashArray: const <double>[5, 5],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildPatternRecognitionResults() {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(12),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.grey.withOpacity(0.1),
  //           spreadRadius: 1,
  //           blurRadius: 4,
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Text(
  //           'AI Pattern Recognition',
  //           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //         ),
  //         const SizedBox(height: 16),
  //         _buildPatternItem(
  //           'Evening Social Media Spike',
  //           'Detected pattern: Heavy social media usage between 8-10 PM on weekdays',
  //           Colors.orange,
  //         ),
  //         _buildPatternItem(
  //           'Weekend Gaming Sessions',
  //           'Identified: Extended gaming sessions (2+ hours) on weekends',
  //           Colors.red,
  //         ),
  //         _buildPatternItem(
  //           'Morning Productivity Window',
  //           'Optimal focus time: 9-11 AM for productive activities',
  //           Colors.green,
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildAIRecommendations() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.smart_toy, color: Colors.purple),
              const SizedBox(width: 8),
              const Text(
                'AI Recommendations',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildRecommendationItem(
            'Set Evening Limits',
            'Based on your usage patterns, consider setting stricter limits for social media apps after 8 PM.',
            Icons.schedule,
          ),
          _buildRecommendationItem(
            'Morning Focus Block',
            'Your productivity peaks at 9-11 AM. Block distracting apps during this time.',
            Icons.psychology,
          ),
          _buildRecommendationItem(
            'Weekend Balance',
            'Consider setting weekend gaming limits to maintain better work-life balance.',
            Icons.balance,
          ),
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem(String title, String description, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blue, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBehaviorRow(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14))),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendItem(String title, String change, bool isPositive) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            isPositive ? Icons.trending_up : Icons.trending_down,
            color: isPositive ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14))),
          Text(
            change,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isPositive ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatternItem(String title, String description, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(
    String title,
    String description,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.purple, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _exportReport() {
    // Implement report export functionality
    Get.snackbar(
      'Export',
      'Report exported successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Mock data methods - In real implementation, fetch from services
  // All mock data methods removed. Use controller/services for real data in widgets.
}

// Data classes for charts
class ChartData {
  ChartData(this.x, this.y);

  final String x;
  final double y;
}

class HourlyData {
  HourlyData(this.hour, this.usage);

  final String hour;
  final double usage;
}

class CategoryData {
  CategoryData(this.category, this.time);

  final String category;
  final double time;
}

class FocusData {
  FocusData(this.type, this.percentage);

  final String type;
  final double percentage;
}

class WeeklyData {
  WeeklyData(this.day, this.hours);

  final String day;
  final double hours;
}

class AppComparisonData {
  AppComparisonData(this.app, this.thisWeek, this.lastWeek);

  final String app;
  final double thisWeek;
  final double lastWeek;
}

class MonthlyData {
  MonthlyData(this.day, this.usage);

  final int day;
  final double usage;
}

class HeatmapData {
  HeatmapData(this.hour, this.intensity);

  final String hour;
  final double intensity;
}

class BehaviorData {
  BehaviorData(this.day, this.productive, this.neutral, this.risky);

  final String day;
  final double productive;
  final double neutral;
  final double risky;
}

class RiskData {
  RiskData(this.day, this.score);

  final String day;
  final double score;
}
