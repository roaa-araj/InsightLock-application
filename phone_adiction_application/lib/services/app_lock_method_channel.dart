import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/features/authentication/services/authentication_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service to communicate with native Android app locking system
class AppLockMethodChannel extends GetxService {
  static const platform = MethodChannel(
    'com.example.phone_adiction_application/app_lock',
  );

  final RxBool _isLockingActive = false.obs;
  final RxBool _hasOverlayPermission = false.obs;
  final RxBool _hasUsageStatsPermission = false.obs;
  final RxString _currentPin = ''.obs;

  // Getters
  bool get isLockingActive => _isLockingActive.value;

  bool get hasOverlayPermission => _hasOverlayPermission.value;

  bool get hasUsageStatsPermission => _hasUsageStatsPermission.value;

  String get currentPin => _currentPin.value;

  @override
  void onInit() {
    super.onInit();
    _loadStoredPin();
    checkPermissions();
  }

  /// Load stored PIN from SharedPreferences
  Future<void> _loadStoredPin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentPin.value = prefs.getString('app_lock_pin') ?? '';
    } catch (e) {
      debugPrint('❌ Error loading stored PIN: $e');
    }
  }

  /// Set PIN code for app locking
  Future<bool> setPin(String pin) async {
    try {
      if (pin.isEmpty || pin.length < 4) {
        debugPrint('❌ Invalid PIN: must be at least 4 digits');
        return false;
      }

      // Save to native side
      await platform.invokeMethod('setPin', pin);

      // Save to Flutter side
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_lock_pin', pin);
      _currentPin.value = pin;

      debugPrint('✅ PIN set successfully');
      return true;
    } on PlatformException catch (e) {
      debugPrint('❌ Failed to set PIN: ${e.message}');
      return false;
    }
  }

  /// Block apps with specified package names
  Future<bool> blockApps(List<String> packageNames, {String? pin}) async {
    try {
      final authService = Get.find<AuthenticationService>();

      final userPin = authService.currentUser.value?.pinHash ?? "";

      final pinToUse = userPin;//"123456"; //pin ?? _currentPin.value;

      if (pinToUse.isEmpty) {
        debugPrint('❌ Cannot block apps: PIN not set');
        return false;
      }

      if (packageNames.isEmpty) {
        debugPrint('⚠️ No apps to block');
        return true;
      }

      final args = {'app_list': packageNames, 'pin': pinToUse};

      await platform.invokeMethod('blockApps', args);
      _isLockingActive.value = true;

      debugPrint('✅ Blocked ${packageNames.length} apps');
      return true;
    } on PlatformException catch (e) {
      debugPrint('❌ Failed to block apps: ${e.message}');
      return false;
    }
  }

  /// Unblock all apps
  Future<bool> unblockApps() async {
    try {
      await platform.invokeMethod('unblockApps');
      _isLockingActive.value = false;

      debugPrint('✅ All apps unblocked');
      return true;
    } on PlatformException catch (e) {
      debugPrint('❌ Failed to unblock apps: ${e.message}');
      return false;
    }
  }

  /// Stop the locking service
  Future<bool> stopLockingService() async {
    try {
      await platform.invokeMethod('stopLockingService');
      _isLockingActive.value = false;

      debugPrint('✅ Locking service stopped');
      return true;
    } on PlatformException catch (e) {
      debugPrint('❌ Failed to stop service: ${e.message}');
      return false;
    }
  }

  /// Check if overlay permission is granted
  Future<bool> checkOverlayPermission() async {
    try {
      final hasPermission = await platform.invokeMethod(
        'checkOverlayPermission',
      );
      _hasOverlayPermission.value = hasPermission as bool;
      debugPrint('  check overlay permission: ${_hasOverlayPermission.value}');
      return hasPermission;
    } on PlatformException catch (e) {
      debugPrint('❌ Failed to check overlay permission: ${e.message}');
      _hasOverlayPermission.value = false;
      return false;
    }
  }

  /// Request overlay permission
  Future<bool> requestOverlayPermission() async {
    try {
      final granted = await platform.invokeMethod('requestOverlayPermission');
      _hasOverlayPermission.value = granted as bool;
      return granted;
    } on PlatformException catch (e) {
      debugPrint('❌ Failed to request overlay permission: ${e.message}');
      return false;
    }
  }

  /// Check if usage stats permission is granted
  Future<bool> checkUsageStatsPermission() async {
    try {
      final hasPermission = await platform.invokeMethod(
        'checkUsageStatsPermission',
      );
      _hasUsageStatsPermission.value = hasPermission as bool;
      debugPrint(
        '  check _hasUsageStatsPermission permission: ${_hasUsageStatsPermission.value}',
      );
      return hasPermission;
    } on PlatformException catch (e) {
      debugPrint('❌ Failed to check usage stats permission: ${e.message}');
      _hasUsageStatsPermission.value = false;
      return false;
    }
  }

  /// Request usage stats permission
  Future<bool> requestUsageStatsPermission() async {
    try {
      await platform.invokeMethod('requestUsageStatsPermission');
      // Check again after request
      await Future.delayed(Duration(milliseconds: 500));
      return await checkUsageStatsPermission();
    } on PlatformException catch (e) {
      debugPrint('❌ Failed to request usage stats permission: ${e.message}');
      return false;
    }
  }

  /// Check all required permissions
  // Future<void> checkPermissions() async {
  //   await checkOverlayPermission();
  //   await checkUsageStatsPermission();
  // }
  Future<void> checkPermissions() async {
    // Optionally update Rx values if you still want them
    _hasOverlayPermission.value = await checkOverlayPermission();
    _hasUsageStatsPermission.value = await checkUsageStatsPermission();
  }

  Future<bool> get hasAllPermissions async {
    final overlay = await checkOverlayPermission();
    final usage = await checkUsageStatsPermission();
    return overlay && usage;
  }

  /// Check if all required permissions are granted
  //bool get hasAllPermissions => _hasOverlayPermission.value && _hasUsageStatsPermission.value;

  /// Request all required permissions
  Future<bool> requestAllPermissions() async {
    bool overlayGranted = _hasOverlayPermission.value;
    bool usageStatsGranted = _hasUsageStatsPermission.value;

    if (!overlayGranted) {
      overlayGranted = await requestOverlayPermission();
    }

    if (!usageStatsGranted) {
      usageStatsGranted = await requestUsageStatsPermission();
    }

    return overlayGranted && usageStatsGranted;
  }
}

void debugPrint(String message) {
  print('🔒 AppLockMethodChannel: $message');
}
