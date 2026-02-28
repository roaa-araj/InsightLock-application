import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/core/di/service_locator.dart';
import 'package:phone_adiction_application/core/navigation/app_routes.dart';

import 'features/authentication/services/auth_service.dart';
import 'features/blocking_rules/services/blocking_rules_service.dart';
import 'features/notifications/services/enhanced_notification_service.dart';
import 'features/parental_controls/services/parental_service.dart';
import 'features/wellbeing_score/services/wellbeing_service.dart';
import 'services/ai_behavior_service.dart';
import 'services/ai_model_integration_service.dart';

class PhoneAddictionApplication extends StatelessWidget {
  const PhoneAddictionApplication({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();
    return FutureBuilder(
     // future: ServiceLocator().initServices(),
      future: authService.currentUser.value != null
          ? ServiceLocator().initServices()
          : Future.value(),
      builder: (context, snapshot) {
        // if (snapshot.connectionState == ConnectionState.waiting) {
        //   return MaterialApp(
        //     debugShowCheckedModeBanner: false,
        //     home: Scaffold(
        //       body: Center(
        //         child: Column(
        //           mainAxisAlignment: MainAxisAlignment.center,
        //           children: const [
        //             CircularProgressIndicator(),
        //             SizedBox(height: 16),
        //             Text('Loading...'),
        //           ],
        //         ),
        //       ),
        //     ),
        //   );
        // }

        return ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => GetMaterialApp(
            title: 'Phone Addiction Monitor',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue, // your main app color
                brightness: Brightness.light,
              ),
            ),
            // darkTheme: ThemeData(
            //   useMaterial3: true,
            //   colorScheme: ColorScheme.fromSeed(
            //     seedColor: Colors.blue,
            //     brightness: Brightness.dark,
            //   ),
            // ),
            themeMode: ThemeMode.light,
            initialRoute: AppRoutes.splash,
            getPages: AppPages.pages,
            onInit: () {
              // Initialize controllers
             // Get.put(UsageController());
              // Start services
              if(authService.isLoggedIn) {
                Get.find<WellbeingService>();
                Get.find<BlockingRulesService>();
                Get.find<EnhancedNotificationService>();
                Get.find<ParentalService>();
                Get.find<AIBehaviorService>();
                Get.find<AIModelIntegrationService>();
             //   Get.find<AIInsightsService>();
              }
            },
          ),
        );
      },
    );
  }
}
