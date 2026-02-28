import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../features/blocking_rules/models/blocking_models.dart';
import '../features/blocking_rules/controllers/blocking_rules_controller.dart';
import '../core/navigation/app_routes.dart';
import 'app_lock_method_channel.dart' hide debugPrint;

/// Service that handles actual app blocking using native Android implementation
class AppBlockingService extends GetxService {
  // Native method channel
  late final AppLockMethodChannel _methodChannel;
  
  // Dependencies
  late final BlockingRulesController _blockingController;
  
  // State
  final RxBool _isBlockingActive = false.obs;
  final RxList<String> _activelyBlockedApps = <String>[].obs;
  
  // Getters
  bool get isBlockingActive => _isBlockingActive.value;
  List<String> get activelyBlockedApps => _activelyBlockedApps.toList();

  @override
  void onInit() {
    super.onInit();
    debugPrint('🚫 AppBlockingService → Initializing');
    _initializeDependencies();
    _setupAppBlockingSystem();
  }

  @override
  void onClose() {
    super.onClose();
  }

  void _initializeDependencies() {
    try {
      _blockingController = Get.put(BlockingRulesController());// Get.find<BlockingRulesController>();
      _methodChannel = Get.find<AppLockMethodChannel>();
      debugPrint('🚫 Dependencies initialized successfully');
    } catch (e) {
      debugPrint('🚫 ⚠️ Warning: Dependencies not ready: $e');
      // Will be initialized later when available
    }
  }

  /// Initialize app blocking system
  Future<void> _setupAppBlockingSystem() async {
    try {
      debugPrint('🚫 Setting up app blocking system...');
      
      // Enable blocking if permissions are available
      await enableBlocking();
      
      debugPrint('🚫 ✅ App blocking system setup complete');
    } catch (e) {
      debugPrint('🚫 ❌ Failed to setup app blocking system: $e');
    }
  }
  /// Check if a specific app is currently blocked
  bool isAppBlocked(String packageName) {
    try {
      // If blocking is not active, nothing is blocked
      if (!_isBlockingActive.value) return false;

      // Skip system apps (optional, depending on your rules)
      if (_isSystemApp(packageName)) return false;

      // Check if the app is in the actively blocked list
      return _activelyBlockedApps.contains(packageName) ||
          _shouldBlockApp(packageName); // also respect blocking rules
    } catch (e) {
      debugPrint('🚫 ❌ Error checking if app is blocked: $e');
      return false;
    }
  }

  BlockReason? getAppBlockReason(String packageName) {
    try {
      // If the app is not blocked, return null
      if (!isAppBlocked(packageName)) return null;

      // Fetch reason from the blocking controller
      final reason = _blockingController.getBlockReason(packageName);

      return reason;
    } catch (e) {
      debugPrint('🚫 ❌ Error fetching block reason for $packageName: $e');
      return null;
    }
  }

  /// Check if an app should be blocked based on current rules
  bool _shouldBlockApp(String packageName) {
    try {
      // Skip system and launcher apps
      if (_isSystemApp(packageName)) {
        return false;
      }

      // Check with blocking controller
      final isBlocked = _blockingController.isAppBlocked(packageName);
      final blockingEnabled = _blockingController.blockingEnabled.value;
      
      return blockingEnabled && isBlocked;
    } catch (e) {
      debugPrint('🚫 ⚠️ Error checking block status for $packageName: $e');
      return false;
    }
  }

  /// Show the block screen for a blocked app
  Future<void> _showBlockScreen(String packageName) async {
    try {
      // Get app name for display
      String? appName;
      try {
        appName = _getAppDisplayName(packageName);
      } catch (e) {
        debugPrint('🚫 ⚠️ Could not get app name for $packageName: $e');
      }

      // Navigate to block screen
      await Get.toNamed(
        AppRoutes.appBlockScreen,
        arguments: {
          'packageName': packageName,
          'appName': appName,
        },
        preventDuplicates: true,
      );
    } catch (e) {
      debugPrint('🚫 ❌ Error showing block screen for $packageName: $e');
      
      // Fallback: Show a simple dialog
      _showBlockDialog(packageName);
    }
  }

  /// Show a simple block dialog as fallback
  void _showBlockDialog(String packageName) {
    final blockReason = _blockingController.getBlockReason(packageName);
    final blockMessage = _blockingController.getBlockMessage(packageName);
    
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.block,
              color: Colors.red,
              size: 32,
            ),
            SizedBox(width: 12),
            Text('App Blocked'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This app is currently blocked:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 8),
            Text(
              packageName,
              style: TextStyle(
                fontFamily: 'monospace',
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 16),
            if (blockMessage.isNotEmpty) 
              Text(blockMessage),
            if (blockReason != null)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getReasonColor(blockReason).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _getReasonColor(blockReason).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _getReasonDisplayName(blockReason),
                    style: TextStyle(
                      color: _getReasonColor(blockReason),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Understood'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Get display name for an app
  String? _getAppDisplayName(String packageName) {
    try {
      // Try to get app name from usage controller data
      // This is a simplified approach - you could extend this to use installed_apps or other sources
      return packageName.split('.').last.replaceAll('_', ' ').capitalizeFirst;
    } catch (e) {
      return null;
    }
  }

  /// Check if an app is a system app that shouldn't be blocked
  bool _isSystemApp(String packageName) {
    const systemApps = {
      'android',
      'com.android.systemui',
      'com.android.launcher',
      'com.android.launcher3',
      'com.android.settings',
      'com.android.phone',
      'com.android.dialer',
      'com.android.contacts',
      'com.android.mms',
      'com.android.messaging',
    };
    
    // Check if it's a known system app
    if (systemApps.contains(packageName)) {
      return true;
    }
    
    // Check if it starts with android or com.android (excluding third-party apps)
    if (packageName.startsWith('android.') || 
        (packageName.startsWith('com.android.') && !packageName.contains('chrome'))) {
      return true;
    }
    
    return false;
  }

  /// Get color for block reason
  Color _getReasonColor(BlockReason reason) {
    switch (reason) {
      case BlockReason.manual:
        return Colors.orange;
      case BlockReason.timeRestriction:
        return Colors.blue;
      case BlockReason.usageLimit:
        return Colors.purple;
      case BlockReason.aiAddictionProtection:
        return Colors.red;
    }
  }

  /// Get display name for block reason
  String _getReasonDisplayName(BlockReason reason) {
    switch (reason) {
      case BlockReason.manual:
        return 'Manually Blocked';
      case BlockReason.timeRestriction:
        return 'Time Restriction';
      case BlockReason.usageLimit:
        return 'Usage Limit';
      case BlockReason.aiAddictionProtection:
        return 'AI Protection';
    }
  }

  // ===================== PUBLIC METHODS =====================

  /// Enable app blocking functionality
  Future<bool> enableBlocking() async {
    try {
      debugPrint('🚫 Enabling app blocking...');
      final grantedAll = await _methodChannel.hasAllPermissions;
      // Check permissions first
      if (!grantedAll) {
        debugPrint('🚫 ⚠️ Missing required permissions');
        final granted = await _methodChannel.requestAllPermissions();
        if (!granted) {
          debugPrint('🚫 ❌ Permissions not granted');

          debugPrint("Overlay: ${_methodChannel.hasOverlayPermission}");
          debugPrint("Usage: ${_methodChannel.hasUsageStatsPermission}");
          //debugPrint("Accessibility: ${_methodChannel.hasAccessibilityPermission}");

          return false;
        }
      }
      
      _isBlockingActive.value = true;
      
      // Refresh blocked apps to sync with native
      await refreshBlockedApps();
      
      debugPrint('🚫 ✅ App blocking enabled');
      return true;
    } catch (e) {
      debugPrint('🚫 ❌ Failed to enable app blocking: $e');
      _isBlockingActive.value = false;
      return false;
    }
  }

  /// Disable app blocking functionality
  Future<void> disableBlocking() async {
    try {
      debugPrint('🚫 Disabling app blocking...');
      
      await _methodChannel.unblockApps();
      _isBlockingActive.value = false;
      _activelyBlockedApps.clear();
      
      debugPrint('🚫 ✅ App blocking disabled');
    } catch (e) {
      debugPrint('🚫 ❌ Failed to disable app blocking: $e');
    }
  }

  /// Check if we have required permissions for app blocking
  Future<bool> hasBlockingPermissions() async {
    try {
      await _methodChannel.checkPermissions();
      return _methodChannel.hasAllPermissions;
    } catch (e) {
      debugPrint('🚫 ❌ Error checking blocking permissions: $e');
      return false;
    }
  }

  /// Request permissions for app blocking
  Future<bool> requestBlockingPermissions() async {
    try {
      debugPrint('🚫 Requesting app blocking permissions...');
      return await _methodChannel.requestAllPermissions();
    } catch (e) {
      debugPrint('🚫 ❌ Error requesting blocking permissions: $e');
      return false;
    }
  }

  /// Set PIN for app locking
  // Future<bool> setPin(String pin) async {
  //   try {
  //     return await _methodChannel.setPin(pin);
  //   } catch (e) {
  //     debugPrint('🚫 ❌ Failed to set PIN: $e');
  //     return false;
  //   }
  // }

  /// Check if PIN is set
  // bool get hasPinSet => true;// _methodChannel.currentPin.isNotEmpty;

  /// Manually block a specific app
  Future<bool> blockSpecificApp(String packageName) async {
    try {
      debugPrint('🚫 Manually blocking app: $packageName');
      
      // if (!hasPinSet) {
      //   debugPrint('🚫 ⚠️ PIN not set, cannot block apps');
      //   return false;
      // }
      
      if (!_activelyBlockedApps.contains(packageName)) {
        _activelyBlockedApps.add(packageName);
      }
      
      // Update native blocking with all blocked apps
      await _methodChannel.blockApps(_activelyBlockedApps.toList());
      
      debugPrint('🚫 ✅ Successfully blocked $packageName');
      return true;
    } catch (e) {
      debugPrint('🚫 ❌ Failed to block app $packageName: $e');
      return false;
    }
  }

  /// Manually unblock a specific app
  Future<bool> unblockSpecificApp(String packageName) async {
    try {
      debugPrint('🚫 Manually unblocking app: $packageName');
      
      _activelyBlockedApps.remove(packageName);
      
      // Update native blocking with remaining blocked apps
      if (_activelyBlockedApps.isEmpty) {
        await _methodChannel.unblockApps();
      } else {
        await _methodChannel.blockApps(_activelyBlockedApps.toList());
      }
      
      debugPrint('🚫 ✅ Successfully unblocked $packageName');
      return true;
    } catch (e) {
      debugPrint('🚫 ❌ Failed to unblock app $packageName: $e');
      return false;
    }
  }

  /// Refresh the list of blocked apps from the blocking controller
  // Future<void> refreshBlockedApps() async {
  //   try {
  //     if (!_isBlockingActive.value) {
  //       return;
  //     }
  //
  //     final currentlyBlockedApps = _blockingController.currentlyBlockedApps.keys.toList();
  //
  //     // Block newly blocked apps
  //     for (final packageName in currentlyBlockedApps) {
  //       if (!_activelyBlockedApps.contains(packageName)) {
  //         await blockSpecificApp(packageName);
  //       }
  //     }
  //
  //     // Unblock apps that are no longer blocked
  //     final appsToUnblock = _activelyBlockedApps
  //         .where((packageName) => !currentlyBlockedApps.contains(packageName))
  //         .toList();
  //
  //     for (final packageName in appsToUnblock) {
  //       await unblockSpecificApp(packageName);
  //     }
  //
  //     debugPrint('🚫 ✅ Refreshed blocked apps list');
  //   } catch (e) {
  //     debugPrint('🚫 ❌ Error refreshing blocked apps: $e');
  //   }
  // }
  /// Refresh the list of blocked apps from the blocking controller
  Future<List<String>> refreshBlockedApps() async {
    try {
      if (!_isBlockingActive.value) return [];

      final currentlyBlockedAppsFromController =
      _blockingController.currentlyBlockedApps.keys.toList();

      // Block newly blocked apps
      for (final packageName in currentlyBlockedAppsFromController) {
        if (!_activelyBlockedApps.contains(packageName)) {
          await blockSpecificApp(packageName);
        }
      }

      // Unblock apps that are no longer blocked
      final appsToUnblock = _activelyBlockedApps
          .where((packageName) => !currentlyBlockedAppsFromController.contains(packageName))
          .toList();

      for (final packageName in appsToUnblock) {
        //await unblockSpecificApp(packageName);
      }

      debugPrint('🚫 ✅ Refreshed blocked apps list: $_activelyBlockedApps');
      return _activelyBlockedApps.toList();
    } catch (e) {
      debugPrint('🚫 ❌ Error refreshing blocked apps: $e');
      return [];
    }
  }


  /// Get status information for debugging
  Map<String, dynamic> getStatus() {
    return {
      'isBlockingActive': _isBlockingActive.value,
      'activelyBlockedApps': _activelyBlockedApps.toList(),
      //'hasPinSet': hasPinSet,
      'hasOverlayPermission': _methodChannel.hasOverlayPermission,
      'hasUsageStatsPermission': _methodChannel.hasUsageStatsPermission,
    };
  }
}