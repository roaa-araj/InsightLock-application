import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/features/usage_monitoring/controllers/usage_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final UsageController usageController = Get.find<UsageController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Daily Goal Setting
          ListTile(
            title: const Text('Daily Screen Time Goal'),
            subtitle: Obx(() => Text(
              '${usageController.dailyGoal.value.inHours}h ${usageController.dailyGoal.value.inMinutes.remainder(60)}m',
            )),
            trailing: const Icon(Icons.edit),
            onTap: () => _showGoalDialog(context, usageController),
          ),

          const Divider(),

          // Notifications
          SwitchListTile(
            title: const Text('Usage Notifications'),
            subtitle: const Text('Get notified about your screen time'),
            value: true, // TODO: Add to controller
            onChanged: (value) {
              // TODO: Implement notification toggle
            },
          ),

          SwitchListTile(
            title: const Text('Break Reminders'),
            subtitle: const Text('Remind you to take breaks'),
            value: true, // TODO: Add to controller
            onChanged: (value) {
              // TODO: Implement break reminder toggle
            },
          ),

          const Divider(),

          // App Limits
          ListTile(
            title: const Text('App Limits'),
            subtitle: const Text('Set time limits for specific apps'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => Get.toNamed('/limits'),
          ),

          // Parental Controls
          ListTile(
            title: const Text('Parental Controls'),
            subtitle: const Text('Manage child accounts and restrictions'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => Get.toNamed('/parent-dashboard'),
          ),

          const Divider(),

          // Data & Privacy
          ListTile(
            title: const Text('Data & Privacy'),
            subtitle: const Text('Manage your data and privacy settings'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => _showPrivacyDialog(context),
          ),

          // Export Data
          ListTile(
            title: const Text('Export Data'),
            subtitle: const Text('Download your usage data'),
            trailing: const Icon(Icons.download),
            onTap: () {
              // TODO: Implement data export
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data export feature coming soon!')),
              );
            },
          ),

          const Divider(),

          // About
          ListTile(
            title: const Text('About'),
            subtitle: const Text('Version 1.0.0'),
            trailing: const Icon(Icons.info),
            onTap: () => _showAboutDialog(context),
          ),

          // Help & Support
          ListTile(
            title: const Text('Help & Support'),
            subtitle: const Text('Get help and contact support'),
            trailing: const Icon(Icons.help),
            onTap: () {
              // TODO: Implement help screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Help & Support coming soon!')),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showGoalDialog(BuildContext context, UsageController controller) {
    int hours = controller.dailyGoal.value.inHours;
    int minutes = controller.dailyGoal.value.inMinutes.remainder(60);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Daily Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: hours.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Hours',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => hours = int.tryParse(value) ?? hours,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    initialValue: minutes.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) => minutes = int.tryParse(value) ?? minutes,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.updateDailyGoal(Duration(hours: hours, minutes: minutes));
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Data & Privacy'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your data is stored locally on your device.'),
            SizedBox(height: 8),
            Text('We do not collect or share your personal information.'),
            SizedBox(height: 8),
            Text('You can export or delete your data at any time.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Phone Addiction Monitor',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2026 Phone Addiction Monitor',
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: Text(
            'A comprehensive digital wellbeing app that helps you monitor and control your smartphone usage patterns.',
          ),
        ),
      ],
    );
  }
}
