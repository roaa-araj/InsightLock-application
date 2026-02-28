import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/blocking_rules/controllers/blocking_rules_controller.dart';

/// Utility class for managing app blocking permissions
class BlockingPermissionsHelper {
  /// Check if app blocking permissions are granted
  static Future<bool> hasPermissions() async {
    try {
      final controller = Get.find<BlockingRulesController>();
      return await controller.hasBlockingPermissions();
    } catch (e) {
      debugPrint('🚫 Error checking permissions: $e');
      return false;
    }
  }

  /// Request app blocking permissions with user-friendly dialog
  static Future<bool> requestPermissions({
    required BuildContext context,
    bool showDialog = true,
  }) async {
    try {
      final controller = Get.find<BlockingRulesController>();
      
      if (showDialog) {
        return await _showPermissionRequestDialog(context, controller);
      } else {
        return await controller.requestBlockingPermissions();
      }
    } catch (e) {
      debugPrint('🚫 Error requesting permissions: $e');
      return false;
    }
  }

  /// Show a user-friendly permission request dialog
  static Future<bool> _showPermissionRequestDialog(
    BuildContext context,
    BlockingRulesController controller,
  ) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.security,
              color: Theme.of(context).primaryColor,
              size: 32,
            ),
            SizedBox(width: 12),
            Text('App Blocking Permissions'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To protect you from phone addiction, this app needs special permissions to block other apps.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.blue.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'What we need:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Accessibility Service: To detect when blocked apps are opened\n'
                    '• Device Admin (optional): For enhanced blocking protection',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.green.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.privacy_tip_outlined,
                        color: Colors.green,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Your privacy is safe:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• We only monitor apps you choose to block\n'
                    '• No personal data is collected from other apps\n'
                    '• All data stays on your device',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Maybe Later'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back(result: true);
            },
            child: Text('Grant Permissions'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (result == true) {
      return await controller.requestBlockingPermissions();
    }

    return false;
  }

  /// Check permissions and show dialog if needed
  static Future<bool> ensurePermissions(BuildContext context) async {
    final hasPermissions = await BlockingPermissionsHelper.hasPermissions();
    
    if (!hasPermissions) {
      if (context.mounted) {
        return await requestPermissions(context: context, showDialog: true);
      }
      return false;
    }
    
    return true;
  }

  /// Show app blocking status information
  static void showStatusDialog(BuildContext context) {
    try {
      final controller = Get.find<BlockingRulesController>();
      final status = controller.getAppBlockingStatus();
      
      Get.dialog(
        AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(width: 12),
              Text('App Blocking Status'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusRow(
                'Service Active',
                status['isBlockingActive'] as bool? ?? false,
              ),
              SizedBox(height: 8),
              _buildStatusRow(
                'Has Subscription',
                status['hasSubscription'] as bool? ?? false,
              ),
              SizedBox(height: 8),
              Text(
                'Actively Blocked Apps: ${(status['activelyBlockedApps'] as List?)?.length ?? 0}',
                style: TextStyle(fontSize: 16),
              ),
              if (status['error'] != null) ...[
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.red.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Error:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        status['error'].toString(),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text('Close'),
            ),
            if (!(status['isBlockingActive'] as bool? ?? false))
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  requestPermissions(context: context);
                },
                child: Text('Fix Permissions'),
              ),
          ],
        ),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to get blocking status: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  static Widget _buildStatusRow(String label, bool isActive) {
    return Row(
      children: [
        Icon(
          isActive ? Icons.check_circle : Icons.cancel,
          color: isActive ? Colors.green : Colors.red,
          size: 20,
        ),
        SizedBox(width: 8),
        Text(
          '$label: ${isActive ? 'YES' : 'NO'}',
          style: TextStyle(
            fontSize: 16,
            color: isActive ? Colors.green[700] : Colors.red[700],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}