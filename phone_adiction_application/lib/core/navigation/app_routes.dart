import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:phone_adiction_application/core/di/service_locator.dart';
import 'package:phone_adiction_application/features/app_list/pages/app_list_page.dart';
import 'package:phone_adiction_application/features/dashboard/pages/enhanced_dashboard_page.dart';
import 'package:phone_adiction_application/features/reports/pages/enhanced_reports_page.dart';
import 'package:phone_adiction_application/features/settings/pages/enhanced_settings_page.dart';
import 'package:phone_adiction_application/features/notifications/pages/notifications_page.dart';
import 'package:phone_adiction_application/features/wellbeing_score/pages/wellbeing_score_page.dart';
import 'package:phone_adiction_application/features/authentication/pages/create_account_page.dart';
import 'package:phone_adiction_application/features/authentication/pages/user_selection_page.dart';
import 'package:phone_adiction_application/features/blocking_rules/presentation/pages/app_block_screen.dart';
import 'package:phone_adiction_application/features/app_limits/pages/app_limits_page.dart';
import 'package:phone_adiction_application/features/blocking_rules/pages/blocking_rules_page.dart';

import '../../features/main_pages/main_page.dart';
import '../../features/main_pages/splash_page.dart';

class AppRoutes {
  static const String splash = '/';
  static const String mainPage = '/mainPage';
  static const String login = '/login';

  // static const String createAccount = '/createAccount';
  static const String userSelection = '/user-selection';

  //static const String dashboard = '/dashboard';
  static const String enhancedDashboard = '/enhanced-dashboard';
  static const String appList = '/app-list';

  // static const String reports = '/reports';
  static const String enhancedReports = '/enhanced-reports';

  //static const String settings = '/settings';
  static const String enhancedSettings = '/enhanced-settings';
  static const String notifications = '/notifications';
  static const String wellbeing = '/wellbeing';
  static const String limits = '/limits';
  static const String blocking = '/blocking';
  static const String parental = '/parental';
  static const String parentDashboard = '/parent-dashboard';
  static const String safety = '/safety';
  static const String appBlockScreen = '/app-block-screen';
}

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(
      name: AppRoutes.mainPage,
      page: () => const MainScreen(),
      binding: BindingsBuilder(
        () async {
          await setupServiceLocator();
          // Get.put(UsageTrackingService(), permanent: true);
          // Get.put(UsageController(), permanent: true);
        },
      ),
    ),
    // GetPage(name: AppRoutes.createAccount, page: () => const CreateAccount()),
    GetPage(name: AppRoutes.login, page: () => const LoginPage()),
    GetPage(
      name: AppRoutes.userSelection,
      page: () => const UserSelectionPage(),
    ),

    // Main Dashboard Pages
    // GetPage(name: AppRoutes.dashboard, page: () => const DashboardPage()),
    GetPage(
      name: AppRoutes.enhancedDashboard,
      page: () => const EnhancedDashboardPage(),
    ),

    // App and Usage Pages
    GetPage(name: AppRoutes.appList, page: () => const AppListPage()),
    GetPage(name: AppRoutes.wellbeing, page: () => const WellbeingScorePage()),

    // Reports Pages
    //GetPage(name: AppRoutes.reports, page: () => ReportsPage()),
    GetPage(
      name: AppRoutes.enhancedReports,
      page: () => const EnhancedReportsPage(),
    ),

    // Settings Pages
    // GetPage(name: AppRoutes.settings, page: () => const SettingsPage()),
    GetPage(
      name: AppRoutes.enhancedSettings,
      page: () => const EnhancedSettingsPage(),
    ),

    // Notifications
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsPage(),
    ),

    // App Limits and Blocking Rules
    GetPage(
      name: AppRoutes.limits,
      page: () => const AppLimitsPage(),
    ),
    GetPage(
      name: AppRoutes.blocking,
      page: () => const BlockingRulesPage(),
    ),
    GetPage(
      name: AppRoutes.parental,
      page: () => const PlaceholderPage(title: 'Parental Controls'),
    ),
    GetPage(
      name: AppRoutes.parentDashboard,
      page: () => const PlaceholderPage(title: 'Parent Dashboard'),
    ),
    GetPage(
      name: AppRoutes.safety,
      page: () => const PlaceholderPage(title: 'Safety Settings'),
    ),
    
    // App Block Screen
    GetPage(
      name: AppRoutes.appBlockScreen,
      page: () {
        final args = Get.arguments as Map<String, dynamic>? ?? {};
        return AppBlockScreen(
          packageName: args['packageName'] ?? '',
          appName: args['appName'],
        );
      },
    ),
  ];
}

// Placeholder page for unimplemented features
class PlaceholderPage extends StatelessWidget {
  final String title;

  const PlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              '$title Coming Soon',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This feature is currently under development',
              style: TextStyle(fontSize: 16, color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Get.back(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
