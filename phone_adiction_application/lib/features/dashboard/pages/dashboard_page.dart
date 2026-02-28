import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/features/usage_monitoring/controllers/usage_controller.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final UsageController usageController = Get.find<UsageController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone Addiction Monitor'),
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.settings),
        //     onPressed: () => Get.toNamed('/settings'),
        //   ),
        // ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            const Text(
              'Welcome back!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Here\'s your digital wellbeing summary',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Screen Time Card
            Obx(() => _buildScreenTimeCard(usageController)),
            const SizedBox(height: 16),

            // Top Apps Section
            const Text(
              'Top Apps Today',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Obx(() => _buildTopAppsList(usageController)),

            // Quick Actions
            const SizedBox(height: 24),
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildQuickActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildScreenTimeCard(UsageController controller) {
    final progress =
        controller.totalScreenTimeToday.value.inMinutes /
        controller.dailyGoal.value.inMinutes;
    final clampedProgress = progress.clamp(0.0, 1.0);

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Screen Time Today',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${controller.totalScreenTimeToday.value.inHours}h ${controller.totalScreenTimeToday.value.inMinutes.remainder(60)}m',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: clampedProgress,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                clampedProgress > 0.8 ? Colors.red : Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Goal: ${controller.dailyGoal.value.inHours}h ${controller.dailyGoal.value.inMinutes.remainder(60)}m',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppsList(UsageController controller) {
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

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildActionButton(
              context,
              'Set Limits',
              Icons.timer,
              () => Get.toNamed('/limits'),
            ),
            _buildActionButton(
              context,
              'View Reports',
              Icons.analytics,
              () => Get.toNamed('/reports'),
            ),
          ],
        ),
        SizedBox(height: 10),
        _buildActionButton(
          context,
          'Wellbeing',
          Icons.favorite,
          () => Get.toNamed('/wellbeing'),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}
