import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../app_list/pages/app_list_page.dart';
import '../dashboard/pages/enhanced_dashboard_page.dart';
import '../reports/pages/enhanced_reports_page.dart';
import '../settings/pages/enhanced_settings_page.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RxInt currentIndex = 0.obs;

    final List<Widget> _pages = [
      const EnhancedDashboardPage(),
      const AppListPage(),
      const EnhancedReportsPage(),
      const EnhancedSettingsPage(),
    ];

    return Obx(
      () => Scaffold(
        body: _pages[currentIndex.value],
        bottomNavigationBar: NavigationBar(
          height: 60.h,
          selectedIndex: currentIndex.value,
          backgroundColor: Colors.blue[600],
          onDestinationSelected: (index) {
            currentIndex.value = index;
          },
          labelTextStyle: MaterialStateProperty.all(
            TextStyle(color: Colors.white, fontSize: 12.sp),
          ),
          indicatorColor: Colors.blue[700],
          destinations:  [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: Colors.white,size: 24.sp,),
              selectedIcon: Icon(Icons.dashboard, color: Colors.white,size: 28.sp,),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.apps_outlined, color: Colors.white,size: 24.sp,),
              selectedIcon: Icon(Icons.apps, color: Colors.white,size: 28.sp,),
              label: 'Apps',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined, color: Colors.white,size: 24.sp,),
              selectedIcon: Icon(Icons.analytics, color: Colors.white,size: 28.sp,),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined, color: Colors.white,size: 24.sp,),
              selectedIcon: Icon(Icons.settings, color: Colors.white,size: 28.sp,),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
