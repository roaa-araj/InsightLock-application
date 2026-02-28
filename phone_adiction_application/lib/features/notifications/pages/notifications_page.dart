import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/features/notifications/services/enhanced_notification_service.dart';
import 'package:intl/intl.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notificationService = Get.find<EnhancedNotificationService>();
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Notifications'),
        elevation: 0,
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: () => _showClearHistoryDialog(notificationService),
          ),
        ],
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              child: const TabBar(
                labelColor: Colors.blue,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.blue,
                tabs: [
                  Tab(icon: Icon(Icons.settings), text: 'Settings'),
                  Tab(icon: Icon(Icons.notifications), text: 'History'),
                  Tab(icon: Icon(Icons.family_restroom), text: 'Parental'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildSettingsTab(notificationService),
                  _buildHistoryTab(notificationService),
                  _buildParentalTab(notificationService),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTab(EnhancedNotificationService service) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main Settings Card
          _buildSettingsCard(
            'General Settings',
            Icons.settings,
            [
              Obx(() => _buildSwitchTile(
                'Enable Notifications',
                'Receive smart usage alerts and reminders',
                service.notificationsEnabled,
                (value) => service.toggleNotifications(value),
                Icons.notifications_active,
              )),
              Obx(() => _buildSwitchTile(
                'Intelligent Notifications',
                'AI-powered adaptive notification timing',
                service.intelligentNotifications,
                (value) => service.toggleIntelligentNotifications(value),
                Icons.psychology,
              )),
            ],
          ),
          const SizedBox(height: 16),

          // Notification Types Card
          _buildSettingsCard(
            'Notification Types',
            Icons.category,
            [
              _buildSwitchTile(
                'Usage Warnings',
                'Alerts when approaching daily limits',
                true, // You'll need to add observables for these
                (value) => service.updateNotificationSettings(usageWarnings: value),
                Icons.warning_amber,
              ),
              _buildSwitchTile(
                'Break Reminders',
                'Suggestions to take regular breaks',
                true,
                (value) => service.updateNotificationSettings(breakReminders: value),
                Icons.self_improvement,
              ),
              _buildSwitchTile(
                'AI Insights',
                'Personalized behavior analysis alerts',
                true,
                (value) => service.updateNotificationSettings(aiInsights: value),
                Icons.lightbulb,
              ),
              _buildSwitchTile(
                'Weekly Reports',
                'Summary of your digital wellness',
                true,
                (value) => service.updateNotificationSettings(weeklyReports: value),
                Icons.assessment,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Timing Settings Card
          _buildTimingSettingsCard(service),
          const SizedBox(height: 16),

          // Quick Actions Card
          _buildQuickActionsCard(service),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(EnhancedNotificationService service) {
    return Obx(() {
      final notifications = service.notificationHistory;
      
      if (notifications.isEmpty) {
        return _buildEmptyHistory();
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return _buildNotificationHistoryItem(notification, index == 0);
        },
      );
    });
  }

  Widget _buildParentalTab(EnhancedNotificationService service) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Parental Notifications Card
          _buildSettingsCard(
            'Parental Controls',
            Icons.family_restroom,
            [
              Obx(() => _buildSwitchTile(
                'Parental Notifications',
                'Receive alerts about your child\'s usage',
                service.parentalNotifications,
                (value) => service.toggleParentalNotifications(value),
                Icons.child_care,
              )),
            ],
          ),
          const SizedBox(height: 16),

          // Alert Types Card
          _buildSettingsCard(
            'Alert Types',
            Icons.notifications_active,
            [
              _buildInfoTile(
                'App Limit Exceeded',
                'When your child exceeds app time limits',
                Icons.timer_off,
              ),
              _buildInfoTile(
                'New App Installed',
                'When new apps are installed on child device',
                Icons.download,
              ),
              _buildInfoTile(
                'Usage Spike',
                'When there\'s a sudden increase in usage',
                Icons.trending_up,
              ),
              _buildInfoTile(
                'Weekly Reports',
                'Summary of child\'s digital wellness',
                Icons.report,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Test Notifications Card
          _buildTestNotificationsCard(service),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue[600], size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue[600]),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.blue[600],
        ),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildInfoTile(String title, String subtitle, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey[600]),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildTimingSettingsCard(EnhancedNotificationService service) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, color: Colors.blue[600], size: 24),
                const SizedBox(width: 12),
                const Text(
                  'Notification Timing',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Quiet Hours',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildTimeSelector('Start', '22:00'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTimeSelector('End', '07:00'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Maximum Notifications Per Hour',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Slider(
              value: 2.0,
              min: 1.0,
              max: 10.0,
              divisions: 9,
              label: '2',
              onChanged: (value) {
                // Update notification frequency
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelector(String label, String time) {
    return GestureDetector(
      onTap: () {
        // Show time picker
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsCard(EnhancedNotificationService service) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flash_on, color: Colors.blue[600], size: 24),
                const SizedBox(width: 12),
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    'Test Notification',
                    Icons.notification_add,
                    () => _sendTestNotification(service),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    'Clear History',
                    Icons.clear_all,
                    () => _showClearHistoryDialog(service),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue[50],
        foregroundColor: Colors.blue[700],
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildTestNotificationsCard(EnhancedNotificationService service) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bug_report, color: Colors.orange[600], size: 24),
                const SizedBox(width: 12),
                const Text(
                  'Test Notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Test different types of parental notifications:',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTestButton(
                  'App Limit',
                  () => service.sendAppLimitExceeded('Instagram', 'Alex'),
                ),
                _buildTestButton(
                  'New App',
                  () => service.sendNewAppInstalled('TikTok', 'Alex'),
                ),
                _buildTestButton(
                  'Usage Spike',
                  () => service.sendUsageSpike('Alex', 45),
                ),
                _buildTestButton(
                  'Weekly Report',
                  () => service.sendWeeklyReport('Alex', {'wellbeingScore': 75}),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestButton(String label, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      child: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.orange[700],
        side: BorderSide(color: Colors.orange[300]!),
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Notifications will appear here as they arrive',
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationHistoryItem(NotificationData notification, bool isLatest) {
    Color typeColor = _getNotificationTypeColor(notification.type);
    IconData typeIcon = _getNotificationTypeIcon(notification.type);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: isLatest ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isLatest 
          ? BorderSide(color: Colors.blue[200]!, width: 1)
          : BorderSide.none,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: typeColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(typeIcon, color: typeColor, size: 20),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: isLatest ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              notification.body,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d, yyyy • HH:mm').format(notification.timestamp),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        trailing: isLatest 
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'New',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.blue[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
        isThreeLine: true,
      ),
    );
  }

  Color _getNotificationTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.usageWarning:
        return Colors.orange;
      case NotificationType.goalReminder:
        return Colors.blue;
      case NotificationType.breakSuggestion:
        return Colors.green;
      case NotificationType.focusMode:
        return Colors.purple;
      case NotificationType.parentalAlert:
        return Colors.red;
      case NotificationType.aiInsight:
        return Colors.deepPurple;
      case NotificationType.weeklyReport:
        return Colors.teal;
      case NotificationType.appLimit:
        return Colors.amber;
    }
  }

  IconData _getNotificationTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.usageWarning:
        return Icons.warning_amber;
      case NotificationType.goalReminder:
        return Icons.flag;
      case NotificationType.breakSuggestion:
        return Icons.self_improvement;
      case NotificationType.focusMode:
        return Icons.psychology;
      case NotificationType.parentalAlert:
        return Icons.family_restroom;
      case NotificationType.aiInsight:
        return Icons.lightbulb;
      case NotificationType.weeklyReport:
        return Icons.assessment;
      case NotificationType.appLimit:
        return Icons.timer;
    }
  }

  void _sendTestNotification(EnhancedNotificationService service) {
    // Send a test notification
    Get.snackbar(
      'Test Notification Sent',
      'Check your notification panel',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showClearHistoryDialog(EnhancedNotificationService service) {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to clear all notification history?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              service.clearNotificationHistory();
              Get.back();
              Get.snackbar(
                'History Cleared',
                'All notification history has been cleared',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}