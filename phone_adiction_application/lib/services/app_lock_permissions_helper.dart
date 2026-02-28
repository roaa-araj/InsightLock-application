import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/app_lock_method_channel.dart';

class AppLockPermissionsHelper {
  static final AppLockMethodChannel _methodChannel = Get.find<AppLockMethodChannel>();

  /// Show permissions request dialog
  static Future<bool> showPermissionsDialog(BuildContext context) async {
    await _methodChannel.checkPermissions();
    
    final needsOverlay = !_methodChannel.hasOverlayPermission;
    final needsUsageStats = !_methodChannel.hasUsageStatsPermission;
    
    if (!needsOverlay && !needsUsageStats) {
      return true; // All permissions granted
    }

    return await Get.dialog<bool>(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.security, color: Colors.orange),
            SizedBox(width: 12),
            Text('Permissions Required'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'App Lock needs special permissions to function properly:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),
              
              if (needsOverlay) ...[
                _permissionItem(
                  icon: Icons.layers,
                  title: 'Display Over Other Apps',
                  description: 'Required to show the lock screen when you open a blocked app.',
                  granted: false,
                ),
                const SizedBox(height: 12),
              ],
              
              if (needsUsageStats) ...[
                _permissionItem(
                  icon: Icons.bar_chart,
                  title: 'Usage Access',
                  description: 'Required to detect when blocked apps are opened.',
                  granted: false,
                ),
              ],
              
              const SizedBox(height: 16),
              
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.privacy_tip, size: 20, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your privacy is protected. These permissions are only used for app blocking.',
                        style: TextStyle(fontSize: 12, color: Colors.blue[900]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back(result: true);
              await requestAllPermissions();
            },
            child: const Text('Grant Permissions'),
          ),
        ],
      ),
      barrierDismissible: false,
    ) ?? false;
  }

  /// Request all required permissions
  static Future<bool> requestAllPermissions() async {
    Get.dialog(
      const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Requesting permissions...'),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    final granted = await _methodChannel.requestAllPermissions();
    
    Get.back(); // Close loading dialog

    if (granted) {
      Get.snackbar(
        'Success',
        'All permissions granted',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        'Permissions Required',
        'Please grant all required permissions for app lock to work',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        snackPosition: SnackPosition.BOTTOM,
      );
    }

    return granted;
  }

  /// Check permission status and show info if needed
  static Future<bool> checkAndRequestPermissions(BuildContext context) async {
    await _methodChannel.checkPermissions();
    final grantedAll = await _methodChannel.hasAllPermissions;

    if (grantedAll) {
      return true;
    }

    return await showPermissionsDialog(context);
  }

  static Widget _permissionItem({
    required IconData icon,
    required String title,
    required String description,
    required bool granted,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: granted ? Colors.green[50] : Colors.orange[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: granted ? Colors.green[700] : Colors.orange[700],
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        Icon(
          granted ? Icons.check_circle : Icons.warning,
          color: granted ? Colors.green : Colors.orange,
          size: 20,
        ),
      ],
    );
  }

  /// Show permissions status
  static void showPermissionStatus() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Obx(() {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Permission Status',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _permissionItem(
                icon: Icons.layers,
                title: 'Display Over Other Apps',
                description: 'Show lock screen over blocked apps',
                granted: _methodChannel.hasOverlayPermission,
              ),
              const SizedBox(height: 16),
              _permissionItem(
                icon: Icons.bar_chart,
                title: 'Usage Access',
                description: 'Detect when apps are opened',
                granted: _methodChannel.hasUsageStatsPermission,
              ),
              const SizedBox(height: 24),
              // if (!grantedAll)
              //   SizedBox(
              //     width: double.infinity,
              //     child: ElevatedButton(
              //       onPressed: () async {
              //         Get.back();
              //         await requestAllPermissions();
              //       },
              //       child: const Text('Grant Missing Permissions'),
              //     ),
              //   ),
            ],
          );
        }),
      ),
    );
  }
}
