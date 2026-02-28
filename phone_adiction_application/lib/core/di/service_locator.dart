import 'package:get/get.dart';
import 'package:phone_adiction_application/features/usage_monitoring/services/usage_tracking_service.dart';
import 'package:phone_adiction_application/features/wellbeing_score/services/wellbeing_service.dart';
import 'package:phone_adiction_application/features/blocking_rules/services/blocking_rules_service.dart';
import 'package:phone_adiction_application/features/blocking_rules/controllers/blocking_rules_controller.dart';
import 'package:phone_adiction_application/features/notifications/services/enhanced_notification_service.dart';
import 'package:phone_adiction_application/features/parental_controls/services/parental_service.dart';
import 'package:phone_adiction_application/features/authentication/services/auth_service.dart';
import 'package:phone_adiction_application/features/authentication/services/authentication_service.dart';
import 'package:phone_adiction_application/services/ai_behavior_service.dart';
import 'package:phone_adiction_application/services/ai_model_integration_service.dart';
import 'package:phone_adiction_application/services/app_blocking_service.dart';
import 'package:phone_adiction_application/services/app_lock_method_channel.dart';
import 'package:phone_adiction_application/services/daily_goals_service.dart';
import 'package:phone_adiction_application/services/app_limits_service.dart';

import '../../features/usage_monitoring/controllers/usage_controller.dart';

// Top-level setup function
Future<void> setupServiceLocator() async {
  await ServiceLocator().initServices();
}

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();

  factory ServiceLocator() => _instance;

  ServiceLocator._internal();

  Future<void> initServices() async {
    // Hive is already initialized in main.dart
    // await Hive.initFlutter();

    // Register authentication services first
    Get.put(AuthService(), permanent: true);
    Get.put(AuthenticationService(), permanent: true);
    
    // Register app lock method channel (needed by AppBlockingService)
    Get.put(AppLockMethodChannel(), permanent: true);
    
    // Register other services
    Get.lazyPut(() => UsageTrackingService(), fenix: true);
    Get.lazyPut(() => UsageController(), fenix: true);
    Get.lazyPut(() => WellbeingService(), fenix: true);
    Get.lazyPut(() => BlockingRulesService(), fenix: true);
    Get.lazyPut(() => AppBlockingService(), fenix: true);
    Get.lazyPut(() => EnhancedNotificationService(), fenix: true);
    Get.lazyPut(() => DailyGoalsService(), fenix: true);
    Get.lazyPut(() => AppLimitsService(), fenix: true);
    Get.lazyPut(() => ParentalService(), fenix: true);
    Get.lazyPut(() => AIModelIntegrationService(), fenix: true);
    Get.lazyPut(() => AIBehaviorService(), fenix: true);
    //Get.lazyPut(() => AIInsightsService(), fenix: true);
    // Register controllers
    Get.lazyPut(() => BlockingRulesController(), fenix: true);
  }

  // Convenience getters for commonly used services
  AuthService get authService => Get.find<AuthService>();
  AuthenticationService get authenticationService => Get.find<AuthenticationService>();
  UsageTrackingService get usageService => Get.find<UsageTrackingService>();
  WellbeingService get wellbeingService => Get.find<WellbeingService>();
  BlockingRulesService get blockingService => Get.find<BlockingRulesService>();
  AppBlockingService get appBlockingService => Get.find<AppBlockingService>();
  AppLockMethodChannel get appLockMethodChannel => Get.find<AppLockMethodChannel>();
  BlockingRulesController get blockingController => Get.find<BlockingRulesController>();
  AppLimitsService get appLimitsService => Get.find<AppLimitsService>();
  EnhancedNotificationService get notificationService => Get.find<EnhancedNotificationService>();
  ParentalService get parentalService => Get.find<ParentalService>();
  AIBehaviorService get aiService => Get.find<AIBehaviorService>();
  AIModelIntegrationService get aiModelService => Get.find<AIModelIntegrationService>();
  //AIInsightsService get aiInsightsService => Get.find<AIInsightsService>();
}
