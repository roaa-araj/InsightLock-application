import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/features/usage_monitoring/controllers/usage_controller.dart';
import 'package:phone_adiction_application/features/notifications/services/enhanced_notification_service.dart';
import 'package:phone_adiction_application/features/blocking_rules/controllers/blocking_rules_controller.dart';
import 'package:phone_adiction_application/core/utils/blocking_permissions_helper.dart';
import 'package:phone_adiction_application/services/daily_goals_service.dart';
import 'package:phone_adiction_application/features/authentication/services/auth_service.dart';
import 'package:phone_adiction_application/models/user_models.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class EnhancedSettingsPage extends StatelessWidget {
  const EnhancedSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(),

            // Daily Goals Section
            _buildDailyGoalsSection(),

            // Usage Controls Section
            _buildUsageControlsSection(),

            // App Blocking Permissions Section
            _buildBlockingPermissionsSection(),

            // Notifications Section
            _buildNotificationsSection(),

            // Privacy & Data Section
            _buildPrivacySection(),

            // AI & Intelligence Section
            _buildAISection(),

            // Parental Controls Section
           // _buildParentalSection(),

            // Advanced Settings Section
          //  _buildAdvancedSection(),

            // Help & Support Section
            //_buildHelpSection(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final AuthService authService = Get.find<AuthService>();
    
    return Obx(() {
      final user = authService.currentUser.value;
      if (user == null) {
        return const SizedBox.shrink();
      }

      return GestureDetector(
        onTap: () => _showEditProfileDialog(user),
        child: Container(
          margin: const EdgeInsets.all(16),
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
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: Text(
                  user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        user.userType == UserType.personal ? 'Personal Account' : 'Child Account',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit, color: Colors.white.withOpacity(0.8)),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildDailyGoalsSection() {
    final DailyGoalsService goalsService = Get.find<DailyGoalsService>();

    return _buildSettingsSection('Daily Goals', Icons.flag_outlined, [
      Obx(() {
        final goals = goalsService.currentGoals.value;
        if (goals == null) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            _buildGoalTile(
              'Screen Time Goal',
              'Set your daily screen time target',
              goals.screenTimeGoalFormatted,
              Icons.smartphone,
              () => _showScreenTimeGoalDialog(goalsService, goals.screenTimeGoal),
            ),
            _buildGoalTile(
              'Focus Time Goal',
              'Set daily productive focus target',
              goals.focusTimeGoalFormatted,
              Icons.psychology,
              () => _showFocusGoalDialog(goalsService, goals.focusTimeGoal),
            ),
            _buildGoalTile(
              'Break Frequency',
              'Set how often to take breaks',
              goals.breakFrequencyFormatted,
              Icons.self_improvement,
              () => _showBreakFrequencyDialog(goalsService, goals.breakFrequency),
            ),
            _buildGoalTile(
              'Account Security',
              'Set or update your PIN',
              '••••••',
              Icons.lock,
              () => _showPINManagementDialog(),
            ),
          ],
        );
      }),
    ]);
  }

  Widget _buildUsageControlsSection() {
    return _buildSettingsSection('Usage Controls', Icons.security, [
      _buildNavigationTile(
        'App Limits',
        'Set time limits for specific apps',
        Icons.timer,
        '/limits',
      ),
      _buildNavigationTile(
        'Blocking Rules',
        'Create smart blocking rules',
        Icons.block,
        '/blocking',
      ),
      // _buildSwitchTile(
      //   'Focus Mode',
      //   'Block distracting apps during focus time',
      //   true,
      //   (value) {
      //     // Toggle focus mode
      //   },
      //   Icons.center_focus_strong,
      // ),
      // _buildSwitchTile(
      //   'Bedtime Mode',
      //   'Automatically restrict apps at bedtime',
      //   false,
      //   (value) {
      //     // Toggle bedtime mode
      //   },
      //   Icons.bedtime,
      // ),
    ]);
  }

  Widget _buildBlockingPermissionsSection() {
    try {
      final blockingController = Get.find<BlockingRulesController>();
      
      return _buildSettingsSection('App Blocking System', Icons.admin_panel_settings, [
        Obx(() {
          final isActive = blockingController.isAppBlockingActive;
          
          return Builder(
            builder: (context) => _buildTile(
              'Blocking Service Status',
              isActive ? 'Active and monitoring apps' : 'Inactive - permissions needed',
              isActive ? Icons.check_circle : Icons.warning,
              onTap: () => BlockingPermissionsHelper.showStatusDialog(context),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isActive ? Colors.green.withValues(alpha: 0.3) : Colors.orange.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  isActive ? 'ACTIVE' : 'INACTIVE',
                  style: TextStyle(
                    color: isActive ? Colors.green[700] : Colors.orange[700],
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }),
        FutureBuilder<bool>(
          future: BlockingPermissionsHelper.hasPermissions(),
          builder: (context, snapshot) {
            final hasPermissions = snapshot.data ?? false;
            final isLoading = snapshot.connectionState == ConnectionState.waiting;
            
            return _buildTile(
              'App Blocking Permissions',
              hasPermissions 
                  ? 'All required permissions granted' 
                  : isLoading 
                    ? 'Checking permissions...' 
                    : 'Tap to grant permissions',
              hasPermissions ? Icons.verified_user : Icons.shield,
              onTap: hasPermissions 
                  ? null 
                  : () => BlockingPermissionsHelper.requestPermissions(context: context),
              trailing: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: hasPermissions ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: hasPermissions ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        hasPermissions ? 'GRANTED' : 'REQUIRED',
                        style: TextStyle(
                          color: hasPermissions ? Colors.green[700] : Colors.red[700],
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            );
          },
        ),
        // _buildTile(
        //   'Refresh Blocking System',
        //   'Sync blocked apps and check service status',
        //   Icons.refresh,
        //   onTap: () async {
        //     try {
        //       final blockingController = Get.find<BlockingRulesController>();
        //       await blockingController.enableBlocking();
        //       Get.snackbar(
        //         'Success',
        //         'App blocking system refreshed',
        //         backgroundColor: Colors.green,
        //         colorText: Colors.white,
        //         icon: Icon(Icons.check_circle, color: Colors.white),
        //       );
        //     } catch (e) {
        //       Get.snackbar(
        //         'Error',
        //         'Failed to refresh blocking system: $e',
        //         backgroundColor: Colors.red,
        //         colorText: Colors.white,
        //         icon: Icon(Icons.error, color: Colors.white),
        //       );
        //     }
        //   },
        // ),
      ]);
    } catch (e) {
      // Fallback if blocking controller is not available
      return _buildSettingsSection('App Blocking System', Icons.admin_panel_settings, [
        _buildTile(
          'Setup Required',
          'App blocking system not initialized',
          Icons.warning,
          onTap: () {
            Get.snackbar(
              'Setup Required',
              'Please complete app setup to enable blocking features',
              backgroundColor: Colors.orange,
              colorText: Colors.white,
            );
          },
        ),
      ]);
    }
  }

  Widget _buildNotificationsSection() {
    final notificationService = Get.find<EnhancedNotificationService>();

    return _buildSettingsSection('Notifications', Icons.notifications, [
      Obx(
        () => _buildSwitchTile(
          'Smart Notifications',
          'AI-powered adaptive notifications',
          notificationService.intelligentNotifications,
          (value) => notificationService.toggleIntelligentNotifications(value),
          Icons.psychology,
        ),
      ),
      _buildSwitchTile(
        'Usage Alerts',
        'Warnings when approaching limits',
        true,
        (value) => notificationService.updateNotificationSettings(
          usageWarnings: value,
        ),
        Icons.warning_amber,
      ),
      _buildSwitchTile(
        'Break Reminders',
        'Gentle reminders to take breaks',
        true,
        (value) => notificationService.updateNotificationSettings(
          breakReminders: value,
        ),
        Icons.schedule,
      ),
      _buildNavigationTile(
        'Notification Settings',
        'Manage all notification preferences',
        Icons.tune,
        '/notifications',
      ),
    ]);
  }

  Widget _buildPrivacySection() {
    return _buildSettingsSection('Privacy & Data', Icons.privacy_tip, [
      _buildSwitchTile(
        'Local Processing',
        'Process data on device only',
        true,
        (value) {
          // Toggle local processing
        },
        Icons.phone_android,
      ),
      // _buildSwitchTile(
      //   'Anonymous Analytics',
      //   'Help improve the app (anonymized)',
      //   false,
      //   (value) {
      //     // Toggle analytics
      //   },
      //   Icons.analytics,
      // ),
      // _buildNavigationTile(
      //   'Data Export',
      //   'Download your usage data',
      //   Icons.download,
      //   null,
      //   onTap: () => _exportData(),
      // ),
      _buildNavigationTile(
        'Privacy Policy',
        'Read our privacy policy',
        Icons.description,
        null,
        onTap: () => _showPrivacyPolicy(),
      ),
    ]);
  }

  Widget _buildAISection() {
    return _buildSettingsSection('AI & Intelligence', Icons.smart_toy, [
      _buildSwitchTile(
        'AI Behavior Analysis',
        'Enable intelligent usage pattern analysis',
        true,
        (value) {
          // Toggle AI analysis
        },
        Icons.psychology,
      ),
      _buildSwitchTile(
        'Personalized Insights',
        'Receive AI-generated recommendations',
        true,
        (value) {
          // Toggle AI insights
        },
        Icons.lightbulb,
      ),
      // _buildSliderTile(
      //   'AI Sensitivity',
      //   'How sensitive should AI detection be?',
      //   0.7,
      //   Icons.tune,
      //   (value) {
      //     // Update AI sensitivity
      //   },
      // ),
      // _buildNavigationTile(
      //   'AI Model Info',
      //   'Learn about our AI models',
      //   Icons.info,
      //   null,
      //   onTap: () => _showAIInfo(),
      // ),
    ]);
  }

  Widget _buildParentalSection() {
    return _buildSettingsSection('Parental Controls', Icons.family_restroom, [
      _buildSwitchTile(
        'Parental Mode',
        'Enable parental control features',
        false,
        (value) {
          // Toggle parental mode
        },
        Icons.child_care,
      ),
      _buildNavigationTile(
        'Child Accounts',
        'Manage connected child devices',
        Icons.account_circle,
        '/parental',
      ),
      _buildNavigationTile(
        'Remote Monitoring',
        'View child usage reports',
        Icons.monitor,
        '/parental-dashboard',
      ),
      _buildNavigationTile(
        'Safety Settings',
        'Configure safety and content filters',
        Icons.shield,
        '/safety',
      ),
    ]);
  }

  Widget _buildAdvancedSection() {
    return _buildSettingsSection('Advanced', Icons.settings_applications, [
      _buildNavigationTile(
        'Battery Optimization',
        'Manage background app behavior',
        Icons.battery_std,
        null,
        onTap: () => _showBatteryOptimization(),
      ),
      _buildNavigationTile(
        'Permissions',
        'Manage app permissions',
        Icons.security,
        null,
        onTap: () => _showPermissions(),
      ),
      _buildSwitchTile(
        'Developer Mode',
        'Enable advanced debugging features',
        false,
        (value) {
          // Toggle developer mode
        },
        Icons.developer_mode,
      ),
      _buildNavigationTile(
        'Reset Settings',
        'Reset all settings to default',
        Icons.refresh,
        null,
        onTap: () => _showResetDialog(),
      ),
    ]);
  }

  // Widget _buildHelpSection() {
  //   return _buildSettingsSection('Help & Support', Icons.help, [
  //     _buildNavigationTile(
  //       'Getting Started',
  //       'Learn how to use the app effectively',
  //       Icons.school,
  //       null,
  //       onTap: () => _showTutorial(),
  //     ),
  //     _buildNavigationTile(
  //       'FAQ',
  //       'Frequently asked questions',
  //       Icons.quiz,
  //       null,
  //       onTap: () => _showFAQ(),
  //     ),
  //     _buildNavigationTile(
  //       'Contact Support',
  //       'Get help from our support team',
  //       Icons.support_agent,
  //       null,
  //       onTap: () => _contactSupport(),
  //     ),
  //     _buildNavigationTile(
  //       'About',
  //       'App version and legal information',
  //       Icons.info,
  //       null,
  //       onTap: () => _showAbout(),
  //     ),
  //   ]);
  // }

  Widget _buildSettingsSection(
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: Colors.blue[600], size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildNavigationTile(
    String title,
    String subtitle,
    IconData icon,
    String? route, {
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap ?? (route != null ? () => Get.toNamed(route) : null),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[600],
      ),
    );
  }

  Widget _buildGoalTile(
    String title,
    String subtitle,
    String value,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              color: Colors.blue[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.edit, size: 16),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildTile(
    String title,
    String subtitle,
    IconData icon, {
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle),
      trailing: trailing ?? (onTap != null ? const Icon(Icons.arrow_forward_ios, size: 16) : null),
      onTap: onTap,
    );
  }

  Widget _buildSliderTile(
    String title,
    String subtitle,
    double value,
    IconData icon,
    Function(double) onChanged,
  ) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.grey[600]),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: Text(subtitle),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 56),
          child: Slider(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.blue[600],
            divisions: 10,
            label: '${(value * 100).toInt()}%',
          ),
        ),
      ],
    );
  }

  // Dialog and action methods
  void _showScreenTimeGoalDialog(DailyGoalsService goalsService, Duration currentGoal) {
    int hours = currentGoal.inHours;
    int minutes = currentGoal.inMinutes.remainder(60);

    Get.dialog(
      AlertDialog(
        title: const Text('Set Daily Screen Time Goal'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        const Text('Hours'),
                        DropdownButton<int>(
                          value: hours,
                          items: List.generate(
                            24,
                            (i) => DropdownMenuItem(
                              value: i,
                              child: Text(i.toString()),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() => hours = value!);
                          },
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Minutes'),
                        DropdownButton<int>(
                          value: minutes,
                          items: [0, 15, 30, 45]
                              .map(
                                (i) => DropdownMenuItem(
                                  value: i,
                                  child: Text(i.toString()),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => minutes = value!);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newGoal = Duration(hours: hours, minutes: minutes);
              await goalsService.updateScreenTimeGoal(newGoal);
              Get.back();
              Get.snackbar(
                'Success',
                'Screen time goal updated to ${hours}h ${minutes}m',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showFocusGoalDialog(DailyGoalsService goalsService, Duration currentGoal) {
    int hours = currentGoal.inHours;
    int minutes = currentGoal.inMinutes.remainder(60);

    Get.dialog(
      AlertDialog(
        title: const Text('Set Daily Focus Time Goal'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'How much focused work time do you aim for each day?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        const Text('Hours'),
                        DropdownButton<int>(
                          value: hours,
                          items: List.generate(
                            12,
                            (i) => DropdownMenuItem(
                              value: i,
                              child: Text(i.toString()),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() => hours = value!);
                          },
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Minutes'),
                        DropdownButton<int>(
                          value: minutes,
                          items: [0, 15, 30, 45]
                              .map(
                                (i) => DropdownMenuItem(
                                  value: i,
                                  child: Text(i.toString()),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => minutes = value!);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newGoal = Duration(hours: hours, minutes: minutes);
              await goalsService.updateFocusTimeGoal(newGoal);
              Get.back();
              Get.snackbar(
                'Success',
                'Focus time goal updated to ${hours}h ${minutes}m',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showBreakFrequencyDialog(DailyGoalsService goalsService, Duration currentFrequency) {
    int minutes = currentFrequency.inMinutes;

    Get.dialog(
      AlertDialog(
        title: const Text('Set Break Frequency'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'How often should you be reminded to take a break?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                DropdownButton<int>(
                  value: minutes,
                  isExpanded: true,
                  items: [
                    30,
                    45,
                    60,
                    90,
                    120,
                  ]
                      .map(
                        (i) => DropdownMenuItem(
                          value: i,
                          child: Text('Every ${i} minutes'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => minutes = value!);
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newFrequency = Duration(minutes: minutes);
              await goalsService.updateBreakFrequency(newFrequency);
              Get.back();
              Get.snackbar(
                'Success',
                'Break frequency updated to every $minutes minutes',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(AppUser user) {
    final firstNameController = TextEditingController(text: user.firstName);
    final lastNameController = TextEditingController(text: user.lastName);
    final emailController = TextEditingController(text: user.email);
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Profile'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: firstNameController,
                  decoration: const InputDecoration(
                    labelText: 'First Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your first name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: lastNameController,
                  decoration: const InputDecoration(
                    labelText: 'Last Name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your last name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!GetUtils.isEmail(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final authService = Get.find<AuthService>();
                final updatedUser = user.copyWith(
                  firstName: firstNameController.text.trim(),
                  lastName: lastNameController.text.trim(),
                  email: emailController.text.trim(),
                );

                await authService.updateUser(updatedUser);
                Get.back();
                Get.snackbar(
                  'Success',
                  'Profile updated successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showPINManagementDialog() {
    final authService = Get.find<AuthService>();
    final user = authService.currentUser.value;
    if (user == null) return;

    final currentPINController = TextEditingController();
    final newPINController = TextEditingController();
    final confirmPINController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final hasExistingPIN = user.pinHash != null && user.pinHash!.isNotEmpty;

    Get.dialog(
      AlertDialog(
        title: Text(hasExistingPIN ? 'Update PIN' : 'Set PIN'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasExistingPIN) ...[
                  TextFormField(
                    controller: currentPINController,
                    decoration: const InputDecoration(
                      labelText: 'Current PIN',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your current PIN';
                      }
                      if (value.length != 6) {
                        return 'PIN must be 6 digits';
                      }
                      // Verify current PIN
                      final hashedInput = _hashPIN(value);
                      if (hashedInput != user.pinHash) {
                        return 'Current PIN is incorrect';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: newPINController,
                  decoration: const InputDecoration(
                    labelText: 'New PIN (6 digits)',
                    prefixIcon: Icon(Icons.lock),
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 6,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a new PIN';
                    }
                    if (value.length != 6) {
                      return 'PIN must be 6 digits';
                    }
                    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                      return 'PIN must contain only numbers';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: confirmPINController,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New PIN',
                    prefixIcon: Icon(Icons.lock_clock),
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 6,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your PIN';
                    }
                    if (value != newPINController.text) {
                      return 'PINs do not match';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final hashedPIN = _hashPIN(newPINController.text);
                final updatedUser = user.copyWith(pinHash: hashedPIN);

                await authService.updateUser(updatedUser);
                Get.back();
                Get.snackbar(
                  'Success',
                  hasExistingPIN ? 'PIN updated successfully' : 'PIN set successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _hashPIN(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  void _showGoalDialog(UsageController controller) {
    // Deprecated - kept for backward compatibility
    // Now using _showScreenTimeGoalDialog
    int hours = controller.dailyGoal.value.inHours;
    int minutes = controller.dailyGoal.value.inMinutes.remainder(60);

    Get.dialog(
      AlertDialog(
        title: const Text('Set Daily Screen Time Goal'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        const Text('Hours'),
                        DropdownButton<int>(
                          value: hours,
                          items: List.generate(
                            24,
                            (i) => DropdownMenuItem(
                              value: i,
                              child: Text(i.toString()),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() => hours = value!);
                          },
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Minutes'),
                        DropdownButton<int>(
                          value: minutes,
                          items: [0, 15, 30, 45]
                              .map(
                                (i) => DropdownMenuItem(
                                  value: i,
                                  child: Text(i.toString()),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => minutes = value!);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newGoal = Duration(hours: hours, minutes: minutes);
              controller.updateDailyGoal(newGoal);
              // Update the goal in controller
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    Get.snackbar(
      'Export Started',
      'Your data is being prepared for export...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showPrivacyPolicy() {
    // Show privacy policy
  }

  void _showAIInfo() {
    Get.dialog(
      AlertDialog(
        title: const Text('AI Model Information'),
        content: const Text(
          'Our AI uses K-means clustering to analyze your usage patterns and provide personalized insights. All processing is done locally on your device to protect your privacy.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('OK')),
        ],
      ),
    );
  }

  void _showBatteryOptimization() {
    // Show battery optimization info
  }

  void _showPermissions() {
    // Show permissions dialog
  }

  void _showResetDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to default? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              // Reset settings
              Get.back();
              Get.snackbar(
                'Settings Reset',
                'All settings have been reset to default',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showTutorial() {
    // Show getting started tutorial
  }

  void _showFAQ() {
    // Show FAQ page
  }

  void _contactSupport() {
    // Open contact support
  }

  void _showAbout() {
    Get.dialog(
      AlertDialog(
        title: const Text('About Phone Addiction Monitor'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text(
              'A smart digital wellbeing app powered by AI to help you develop healthier smartphone usage habits.',
            ),
            SizedBox(height: 16),
            Text('© 2024 Digital Wellbeing Solutions'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('OK')),
        ],
      ),
    );
  }
}
