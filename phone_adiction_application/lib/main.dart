import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:phone_adiction_application/app.dart';
import 'package:phone_adiction_application/core/di/service_locator.dart';
import 'package:usage_stats/usage_stats.dart';

import 'features/authentication/services/auth_service.dart';
import 'hive_registrar.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  await Hive.initFlutter();
  
  // Register all Hive adapters
  Hive.registerAdapters();

  // await requestUsagePermission();
  // Initialize dependency injection
  // await setupServiceLocator();
  final authService = Get.put(AuthService());
  await authService.onInit();

  // Only setup services if there is a logged-in user
  if (authService.currentUser.value != null) {
    await setupServiceLocator();
  }

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const PhoneAddictionApplication());
}

// Future<void> requestUsagePermission() async {
//   bool? isGranted = await UsageStats.checkUsagePermission();
//   print('Usage permission granted? $isGranted');
//   if (!(isGranted ?? false)) {
//     // Open settings so user can grant permission
//     await UsageStats.grantUsagePermission();
//   }
// }
