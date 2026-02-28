import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/core/navigation/app_routes.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as charts;
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart' as gauges;
import 'package:phone_adiction_application/features/usage_monitoring/controllers/usage_controller.dart';
import 'package:phone_adiction_application/models/usage_models.dart';
import 'package:phone_adiction_application/services/ai_behavior_service.dart';
import 'package:phone_adiction_application/models/ai_insights.dart';

import '../../main_pages/widgets/custom_app_bar.dart';

class EnhancedDashboardPage extends StatelessWidget {
  const EnhancedDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final UsageController usageController = Get.find<UsageController>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'Digital Wellbeing Dashboard',
        actions: [
          IconButton(
            icon: Icon(
              Icons.notifications_outlined,
              color: Colors.grey[800],
              size: 28.sp,
            ),
            onPressed: () => Get.toNamed(AppRoutes.notifications),
          ),
        ],
      ),
      // appBar:  AppBar(
      //   title: Text(
      //     'Digital Wellbeing Dashboard',
      //     style: TextStyle(
      //       fontSize: 21.sp,
      //       color: Colors.grey.shade900,
      //       fontWeight: FontWeight.w700,
      //     ),
      //   ),
      //   elevation: 0,
      //   backgroundColor: Colors.transparent,
      //   //Colors.blue[600],
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: Icon(
      //         Icons.notifications_outlined,
      //         color: Colors.grey[800],
      //         size: 28.sp,
      //       ),
      //       onPressed: () => Get.toNamed(AppRoutes.notifications),
      //     ),
      //     // IconButton(
      //     //   icon: const Icon(Icons.settings),
      //     //   onPressed: () => Get.toNamed(AppRoutes.enhancedSettings),
      //     // ),
      //   ],
      // ),
      body: RefreshIndicator(
        onRefresh: () => _refreshData(usageController),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              _buildWelcomeSection(),
              const SizedBox(height: 20),

              // Main Stats Grid
              Obx(() => _buildMainStatsGrid(usageController)),
              const SizedBox(height: 20),

              // Screen Time Progress Circle
              _buildScreenTimeCircle(usageController),
              const SizedBox(height: 20),

              // AI Insights Section
              _buildAIInsightsSection(),
              const SizedBox(height: 20),

              // App Usage Breakdown Chart
              _buildAppUsageChart(usageController),
              const SizedBox(height: 20),

              // Weekly Trend Chart
              // _buildWeeklyTrendChart(usageController),
              // const SizedBox(height: 20),

              // Quick Actions
              //_buildQuickActionsGrid(),
              // const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[600]!, Colors.blue[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Here\'s your digital wellbeing summary',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.psychology,
            size: 48,
            color: Colors.white.withOpacity(0.8),
          ),
        ],
      ),
    );
  }

  Widget _buildMainStatsGrid(UsageController controller) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          'Today\'s Screen Time',
          '${controller.totalScreenTimeToday.value.inHours}h ${controller.totalScreenTimeToday.value.inMinutes.remainder(60)}m',
          Icons.smartphone,
          Colors.blue,
        ),
        FutureBuilder<int>(
          future: controller.appLaunchesToday,
          builder: (context, snapshot) {
            return _buildStatCard(
              'App Launches',
              '${snapshot.data ?? 0}',
              Icons.launch,
              Colors.green,
            );
          },
        ),

        Obx(
          () => _buildStatCard(
            'Focus Time',
            '${controller.focusDurationToday.value.inHours}h ${controller.focusDurationToday.value.inMinutes.remainder(60)}m',
            Icons.psychology,
            Colors.purple,
          ),
        ),

        FutureBuilder<AppUsageInfo?>(
          future: controller.mostUsedAppToday,
          builder: (context, snapshot) {
            return _buildStatCard(
              'Most Used App',
              snapshot.data?.appName ?? "Unknown",
              Icons.star,
              Colors.orange,
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.trending_up, color: color, size: 16.sp),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenTimeCircle(UsageController controller) {
    return Obx(() {
      final progress =
          controller.totalScreenTimeToday.value.inMinutes /
          controller.dailyGoal.value.inMinutes;
      final clampedProgress = (progress.clamp(0.0, 1.0) * 100).toDouble();

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              'Daily Goal Progress',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: gauges.SfRadialGauge(
                axes: <gauges.RadialAxis>[
                  gauges.RadialAxis(
                    minimum: 0,
                    maximum: 100,
                    showLabels: false,
                    showTicks: false,
                    axisLineStyle: const gauges.AxisLineStyle(
                      thickness: 0.2,
                      cornerStyle: gauges.CornerStyle.bothCurve,
                      color: Color.fromARGB(30, 0, 169, 181),
                      thicknessUnit: gauges.GaugeSizeUnit.factor,
                    ),
                    pointers: <gauges.GaugePointer>[
                      gauges.RangePointer(
                        value: clampedProgress,
                        width: 0.2,
                        sizeUnit: gauges.GaugeSizeUnit.factor,
                        cornerStyle: gauges.CornerStyle.bothCurve,
                        color: clampedProgress > 80 ? Colors.red : Colors.blue,
                      ),
                    ],
                    annotations: <gauges.GaugeAnnotation>[
                      gauges.GaugeAnnotation(
                        positionFactor: 0.1,
                        angle: 90,
                        widget: Text(
                          '${clampedProgress.toInt()}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              'Goal: ${controller.dailyGoal.value.inHours}h ${controller.dailyGoal.value.inMinutes.remainder(60)}m',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAIInsightsSection() {
    return Obx(
      () => FutureBuilder<AIInsights>(
        future: Get.find<AIBehaviorService>().generateDailyInsights(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          final insights = snapshot.data;
          if (insights == null) {
            return const SizedBox.shrink();
          }

          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.psychology, color: Colors.purple),
                    const SizedBox(width: 8),
                    Text(
                      'AI Insights',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Behavior Classification
                Obx(
                  () => _buildInsightItem(
                    insights.behaviorClassification.value
                        .toString()
                        .toUpperCase(),
                    insights.primaryInsight,
                    Icons.info_outline,
                    _getClassificationColor(
                      insights.behaviorClassification.value,
                    ),
                  ),
                ),

                // Risk Score
                const SizedBox(height: 12),
                _buildInsightItem(
                  'RISK SCORE',
                  '${insights.riskScore.toStringAsFixed(0)}% addiction risk',
                  Icons.warning_outlined,
                  _getRiskColor(insights.riskScore),
                ),

                // Primary Recommendation
                if (insights.recommendations.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildInsightItem(
                    'RECOMMENDATION',
                    insights.recommendations.first,
                    Icons.lightbulb_outline,
                    Colors.amber,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInsightItem(
    String label,
    String text,
    IconData icon,
    Color color,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getClassificationColor(BehaviorClassification classification) {
    switch (classification) {
      case BehaviorClassification.lightUser:
        return Colors.green;
      case BehaviorClassification.moderateUser:
        return Colors.blue;
      case BehaviorClassification.heavyUser:
        return Colors.red;
      // case BehaviorClassification.additiveUser:
      //   return Colors.red;
      case BehaviorClassification.unknown:
        return Colors.grey;
    }
  }

  Color _getRiskColor(double riskScore) {
    if (riskScore >= 80) {
      return Colors.red;
    } else if (riskScore >= 60) {
      return Colors.orange;
    } else if (riskScore >= 40) {
      return Colors.yellow[700]!;
    } else {
      return Colors.green;
    }
  }

  Widget _buildAppUsageChart(UsageController controller) {
    return Obx(() {
      final topApps = controller.topApps.isEmpty ? [] :  controller.topApps.take(5).toList();

      if (topApps.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Text('No app usage data available'),
        );
      }

      final chartData = topApps.map((app) {
        return ChartData(
          app.appName ?? 'Unknown',
          (app.totalTimeInForeground ?? 0) /
              3600000.0, //(1000 * 60), // Convert to minutes
        );
      }).toList();

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Apps Usage',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              child: charts.SfCartesianChart(
                primaryXAxis: charts.CategoryAxis(
                  borderColor: Colors.transparent,
                  majorGridLines: const charts.MajorGridLines(width: 0),
                ),
                primaryYAxis: charts.NumericAxis(
                  title: charts.AxisTitle(text: 'Hours'),
                  majorGridLines: const charts.MajorGridLines(width: 0.1),
                ),

                plotAreaBorderWidth: 0,
                series: <CartesianSeries<ChartData, String>>[
                  ColumnSeries<ChartData, String>(
                    //  dataLabelSettings: DataLabelSettings(),
                    dataSource: chartData,
                    xValueMapper: (ChartData data, _) => data.x,
                    yValueMapper: (ChartData data, _) => data.y,
                    color: Colors.blue[400],
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // Widget _buildWeeklyTrendChart(UsageController controller) {
  //   return Container(
  //     padding: const EdgeInsets.all(20),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(16),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.grey.withOpacity(0.1),
  //           spreadRadius: 1,
  //           blurRadius: 4,
  //           offset: const Offset(0, 2),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           'Weekly Trend',
  //           style: TextStyle(
  //             fontSize: 18,
  //             fontWeight: FontWeight.bold,
  //             color: Colors.black87,
  //           ),
  //         ),
  //         const SizedBox(height: 20),
  //
  //         // Use FutureBuilder to load real weekly data
  //         FutureBuilder<List<ChartData>>(
  //           future: controller.getWeeklyDailyHours(),
  //           // ← your new async method
  //           builder: (context, snapshot) {
  //             if (snapshot.connectionState == ConnectionState.waiting) {
  //               return const Center(child: CircularProgressIndicator());
  //             }
  //
  //             if (snapshot.hasError) {
  //               return Center(
  //                 child: Text(
  //                   'Error loading weekly trend: ${snapshot.error}',
  //                   style: TextStyle(color: Colors.red),
  //                 ),
  //               );
  //             }
  //
  //             if (!snapshot.hasData || snapshot.data!.isEmpty) {
  //               return const Center(
  //                 child: Text(
  //                   'No weekly data available yet',
  //                   style: TextStyle(color: Colors.grey),
  //                 ),
  //               );
  //             }
  //
  //             final chartData = snapshot.data!;
  //
  //             return SizedBox(
  //               height: 200,
  //               child: SfCartesianChart(
  //                 primaryXAxis: CategoryAxis(
  //                   borderColor: Colors.transparent,
  //                   majorGridLines: const MajorGridLines(width: 0),
  //                   labelRotation: -45, // better for day names if needed
  //                 ),
  //                 primaryYAxis: NumericAxis(
  //                   title: AxisTitle(text: 'Hours'),
  //                   majorGridLines: const MajorGridLines(width: 0.5),
  //                 ),
  //                 plotAreaBorderWidth: 0,
  //                 // legend: Legend(
  //                 //   isVisible: true,
  //                 //   position: LegendPosition.bottom,
  //                 //  // legendItemText: 'Screen Time Trend',
  //                 // ),
  //                 series: <CartesianSeries<ChartData, String>>[
  //                   SplineSeries<ChartData, String>(
  //                     dataSource: chartData,
  //                     xValueMapper: (ChartData data, _) => data.x,
  //                     yValueMapper: (ChartData data, _) => data.y,
  //                     color: Colors.green.withOpacity(1),
  //                     width: 3,
  //                     markerSettings: const MarkerSettings(isVisible: true),
  //                     dataLabelSettings: DataLabelSettings(
  //                       isVisible: true,
  //                       labelAlignment: ChartDataLabelAlignment.top,
  //                       textStyle: const TextStyle(fontSize: 10),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             );
  //           },
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // List<ChartData> _getWeeklyData(UsageController controller) {
  //   // Mock data for weekly trend - in real implementation, fetch from service
  //   return [
  //     ChartData('Mon', ),
  //     ChartData('Tue', 3.8),
  //     ChartData('Wed', 5.1),
  //     ChartData('Thu', 4.5),
  //     ChartData('Fri', 6.2),
  //     ChartData('Sat', 7.8),
  //     ChartData('Sun', 5.9),
  //   ];
  // }

  // Widget _buildQuickActionsGrid() {
  //   return GridView.count(
  //     shrinkWrap: true,
  //     physics: const NeverScrollableScrollPhysics(),
  //     crossAxisCount: 2,
  //     mainAxisSpacing: 16,
  //     crossAxisSpacing: 16,
  //     childAspectRatio: 2.5,
  //     children: [
  //       _buildActionCard('Set Limits', Icons.timer_outlined, '/limits'),
  //       _buildActionCard('View Reports', Icons.analytics_outlined, '/reports'),
  //       _buildActionCard('App Blocking', Icons.block_outlined, '/blocking'),
  //       _buildActionCard('Settings', Icons.settings_outlined, '/settings'),
  //     ],
  //   );
  // }

  // Widget _buildActionCard(String title, IconData icon, String routeName) {
  //   return Material(
  //     color: Colors.white,
  //     borderRadius: BorderRadius.circular(12),
  //     child: InkWell(
  //       onTap: () => Get.toNamed(routeName),
  //       borderRadius: BorderRadius.circular(12),
  //       child: Container(
  //         padding: const EdgeInsets.all(16),
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(12),
  //           border: Border.all(color: Colors.grey.withOpacity(0.2)),
  //         ),
  //         child: Row(
  //           children: [
  //             Icon(icon, color: Colors.blue[600], size: 24),
  //             const SizedBox(width: 12),
  //             Text(
  //               title,
  //               style: const TextStyle(
  //                 fontSize: 14,
  //                 fontWeight: FontWeight.w500,
  //                 color: Colors.black87,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Future<void> _refreshData(UsageController controller) async {
    // Refresh data logic here
    await Future.delayed(const Duration(seconds: 1));
  }
}

class ChartData {
  ChartData(this.x, this.y);

  final String x;
  final double y;
}
