import 'dart:math' as math;

import 'package:expansion_widget/expansion_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/core/utils/data_Helper.dart';
import 'package:phone_adiction_application/features/authentication/services/authentication_service.dart';
import 'package:phone_adiction_application/features/usage_monitoring/controllers/usage_controller.dart';

import '../../../services/app_blocking_service.dart';
import '../../../services/app_lock_method_channel.dart';
import '../../../services/app_lock_permissions_helper.dart';
import '../../main_pages/widgets/custom_app_bar.dart';
import '../../../models/usage_models.dart';

class AppListPage extends StatelessWidget {
  const AppListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final UsageController usageController = Get.find<UsageController>();
    //final AuthService authService = Get.find<AuthService>();
    final AuthenticationService authenticationService =
        Get.find<AuthenticationService>();
    // final BlockingRulesController blockingController =
    //     Get.find<BlockingRulesController>();

    final appBlockingService = Get.find<AppBlockingService>();

    final methodChannel = Get.find<AppLockMethodChannel>();

    Widget buildAppList(List<AppUsageInfo> apps) {
      return Column(
        children: apps.map((app) {
          final duration = Duration(
            milliseconds: app.totalTimeInForeground ?? 0,
          );
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            margin: EdgeInsets.only(left: 12.sp, right: 12.sp, bottom: 12.sp),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              leading: const Icon(Icons.android, size: 40),
              title: Text(
                app.appName ?? 'Unknown App',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Usage: ${DataHelper.formatDuration(duration)}'),
                  Text(
                    'Launches: ${app.totalTimeInForeground != null ? 1 : 0}',
                  ),
                ],
              ),
              contentPadding: EdgeInsets.only(left: 12),
              trailing: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.more_vert),
                onPressed: () => _showAppDetails(
                  context,
                  app,
                  //  authService,
                  authenticationService,
                  appBlockingService,
                  methodChannel,
                  //  blockingController,
                ),
              ),
            ),
          );
        }).toList(),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CustomAppBar(title: 'App Usage'),
      body: Obx(
        () => ListView(
          children: [
            if (usageController.blockedApps.isNotEmpty)
              mainWidget(
                subWidget(
                  'Blocked Apps (${usageController.blockedApps.length})',
                  Icons.block,
                  buildAppList(usageController.blockedApps),
                  true,
                  usedColor: Colors.red.shade400,
                ),
                usedColor: Colors.red.shade400,
              ),

            if (usageController.gamesApps.isNotEmpty)
              mainWidget(
                subWidget(
                  'Games (${usageController.gamesApps.length})',
                  Icons.smart_toy_outlined,
                  buildAppList(usageController.gamesApps),
                  true,
                ),
              ),
            // ExpansionTile(
            //   title: Text('Games (${usageController.gamesApps.length})'),
            //   children: [_buildAppList(usageController.gamesApps)],
            // ),
            if (usageController.socialApps.isNotEmpty)
              // ExpansionTile(
              //   title: Text('Social (${usageController.socialApps.length})'),
              //   children: [_buildAppList(usageController.socialApps)],
              // ),
              mainWidget(
                subWidget(
                  'Social (${usageController.socialApps.length})',
                  Icons.message,
                  buildAppList(usageController.socialApps),
                  true,
                ),
              ),
            if (usageController.businessApps.isNotEmpty)
              mainWidget(
                subWidget(
                  'Business (${usageController.businessApps.length})',
                  Icons.business_center,
                  buildAppList(usageController.businessApps),
                  true,
                ),
              ),
            // ExpansionTile(
            //   title: Text(
            //     'Business (${usageController.businessApps.length})',
            //   ),
            //   children: [_buildAppList(usageController.businessApps)],
            // ),
            if (usageController.otherApps.isNotEmpty)
              mainWidget(
                subWidget(
                  'Others (${usageController.otherApps.length})',
                  Icons.settings_applications,
                  buildAppList(usageController.otherApps),
                  true,
                ),
              ),
            // ExpansionTile(
            //   title: Text('Others (${usageController.otherApps.length})'),
            //   children: [_buildAppList(usageController.otherApps)],
            // ),
          ],
        ),
      ),
    );
  }

  void _showAppDetails(
    BuildContext context,
    AppUsageInfo app,
    // AuthService authService,
    AuthenticationService authenticationService,
    AppBlockingService appBlockingService,
    AppLockMethodChannel methChannel,
  ) {
    // final bool isAdult = authService.currentUser.value?.isAdult ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Drag Indicator
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              /// App Name
              Text(
                app.appName ?? 'Unknown App',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              /// Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  //  _buildInfoRow("Package", app.packageName ?? "-"),
                    _buildInfoRow(
                      "First Time",
                      DataHelper.formatDateTime(app.firstTimeStamp),
                    ),
                    _buildInfoRow(
                      "Last Time",
                      DataHelper.formatDateTime(app.lastTimeStamp),
                    ),
                    _buildInfoRow(
                      "Total Usage",
                      DataHelper.formatDuration(
                        Duration(milliseconds: app.totalTimeInForeground ?? 0),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// Block Status Label
              Obx(() {
                final isBlocked = appBlockingService.isAppBlocked(
                  app.packageName ?? "",
                );

                final blockReason = appBlockingService.getAppBlockReason(
                  app.packageName ?? "",
                );

                if (isBlocked) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.block, size: 16, color: Colors.red.shade700),
                        const SizedBox(width: 6),
                        Text(
                          _getBlockStatusText(blockReason),
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),

              const SizedBox(height: 20),

              /// Block / Unblock Button (User Permission Based)
              Obx(() {
                //  final canModify = authenticationService.canModifyBlocking;
                final isBlocked = appBlockingService.isAppBlocked(
                  app.packageName ?? "",
                );

                // if (canModify) {
                return Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isBlocked
                              ? Colors.green
                              : Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          if (isBlocked) {
                            bool pinCorrect = await _verifyPin(
                              context,
                              authenticationService,
                            );
                            if (pinCorrect) {
                              _handleUnblock(context, appBlockingService, app);
                            } else {
                              Get.snackbar(
                                'Error',
                                'Please enter correct pin to unblock ${app.appName}',
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                            }
                          } else {
                            _handleBlock(
                              context,
                              appBlockingService,
                              methChannel,
                              app,
                            );
                          }
                        },
                        // onPressed: blockingController.isLoading
                        //     ? null
                        //     : () async {
                        //         final isPinValid = await _verifyPin(
                        //           context,
                        //           authenticationService,
                        //         );
                        //
                        //         if (!isPinValid) return;
                        //
                        //         if (isBlocked) {
                        //           await _unblockApp(app, blockingController);
                        //         } else {
                        //           await _blockApp(app, blockingController);
                        //         }
                        //
                        //         Navigator.pop(context);
                        //       },

                        // onPressed: blockingController.isLoading
                        //     ? null
                        //     : () async {
                        //         if (isBlocked) {
                        //           await _unblockApp(app, blockingController);
                        //         } else {
                        //           await _blockApp(app, blockingController);
                        //         }
                        //         Navigator.pop(context);
                        //       },
                        icon:
                            // blockingController.isLoading
                            //     ? const SizedBox(
                            //   width: 16,
                            //   height: 16,
                            //   child: CircularProgressIndicator(
                            //     strokeWidth: 2,
                            //     valueColor: AlwaysStoppedAnimation<Color>(
                            //       Colors.white,
                            //     ),
                            //   ),
                            // )
                            //     :
                            Icon(isBlocked ? Icons.check_circle : Icons.block),
                        label: Text(
                          isBlocked
                              ? "Unblock Application"
                              : "Block Application",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    // if (blockingController.statusMessage.isNotEmpty)
                    //   Padding(
                    //     padding: const EdgeInsets.only(top: 8),
                    //     child: Text(
                    //       blockingController.statusMessage,
                    //       style: TextStyle(
                    //         fontSize: 12,
                    //         color: Colors.grey[600],
                    //       ),
                    //       textAlign: TextAlign.center,
                    //     ),
                    //   ),
                  ],
                );
                //} else {
                //   return Container(
                //     width: double.infinity,
                //     padding: const EdgeInsets.symmetric(vertical: 14),
                //     decoration: BoxDecoration(
                //       color: Colors.grey.shade100,
                //       borderRadius: BorderRadius.circular(14),
                //       border: Border.all(color: Colors.grey.shade300),
                //     ),
                //     child: const Text(
                //       "Only users with correct pin can modify blocking",
                //       style: TextStyle(
                //         fontSize: 14,
                //         color: Colors.grey,
                //       ),
                //       textAlign: TextAlign.center,
                //     ),
                //   );
                // }
              }),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleBlock(
    BuildContext context,
    AppBlockingService appBlockingService,
    AppLockMethodChannel methodChannel,
    AppUsageInfo app,
  ) async {
    final hasPermissions = await appBlockingService.hasBlockingPermissions();
    if (!hasPermissions) {
      final granted = await AppLockPermissionsHelper.checkAndRequestPermissions(
        context,
      );
      if (!granted) {
        Get.snackbar(
          'Permissions Required',
          'App locking requires overlay and usage stats permissions',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }
    }

    // Step 3: Enable blocking if not active
    if (!appBlockingService.isBlockingActive) {
      final enabled = await appBlockingService.enableBlocking();
      if (!enabled) {
        Get.snackbar(
          'Error',
          'Failed to enable app blocking',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    }

    // Step 4: Block the app
    final success = await appBlockingService.blockSpecificApp(
      app.packageName ?? "",
    );

    if (success) {
      Get.snackbar(
        'Success',
        '${app.appName} has been blocked',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
    } else {
      Get.snackbar(
        'Error',
        'Failed to block ${app.appName}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Handle unblocking an app
  Future<void> _handleUnblock(
    BuildContext context,
    AppBlockingService appBlockingService,
    AppUsageInfo app,
  ) async {
    // Confirm unblock
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Unblock Application?'),
        content: Text('Are you sure you want to unblock ${app.appName}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text('Unblock'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Unblock the app
    final success = await appBlockingService.unblockSpecificApp(
      app.packageName ?? "",
    );

    if (success) {
      Get.snackbar(
        'Success',
        '${app.appName} has been unblocked',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
    } else {
      Get.snackbar(
        'Error',
        'Failed to unblock ${app.appName}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<bool> _verifyPin(
    BuildContext context,
    AuthenticationService authenticationService,
  ) async {
    final TextEditingController pinController = TextEditingController();
    bool isCorrect = false;

    await Get.defaultDialog(
      title: "Enter PIN",
      content: Column(
        children: [
          TextField(
            controller: pinController,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            decoration: const InputDecoration(
              hintText: "Enter 6-digit PIN",
              counterText: "",
            ),
          ),
        ],
      ),
      textConfirm: "Confirm",
      textCancel: "Cancel",
      onConfirm: () {
        final enteredPin = pinController.text.trim();

        final savedPin = authenticationService.currentUser.value?.pinHash;

        if (enteredPin == savedPin) {
          isCorrect = true;
          Get.back();
        } else {
          Get.snackbar(
            "Error",
            "Incorrect PIN",
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      },
    );

    return isCorrect;
  }

  // String hashPin(String pin) {
  //   return sha256.convert(utf8.encode(pin)).toString();
  // }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text("$title: ", style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _getBlockStatusText(dynamic blockReason) {
    if (blockReason == null) return "Blocked";

    switch (blockReason.toString()) {
      case 'BlockReason.manual':
        return "Manually Blocked";
      case 'BlockReason.timeRestriction':
        return "Time Restricted";
      case 'BlockReason.usageLimit':
        return "Usage Limit Reached";
      case 'BlockReason.aiAddictionProtection':
        return "AI Protection Active";
      default:
        return "Blocked";
    }
  }

  //
  // Future<void> _blockApp(
  //   AppUsageInfo app,
  //   BlockingRulesController blockingController,
  // ) async {
  //   if (app.packageName == null || app.packageName!.isEmpty) {
  //     Get.snackbar(
  //       'Error',
  //       'Cannot block app: Package name not found',
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //       snackPosition: SnackPosition.BOTTOM,
  //     );
  //     return;
  //   }
  //
  //   final reason = 'Manually blocked from App List';
  //   final success = await blockingController.manuallyBlockApp(
  //     app.packageName!,
  //     reason,
  //   );
  //
  //   if (success) {
  //     Get.snackbar(
  //       'Success',
  //       '${app.appName ?? app.packageName} has been blocked',
  //       backgroundColor: Colors.green,
  //       colorText: Colors.white,
  //       snackPosition: SnackPosition.BOTTOM,
  //       icon: const Icon(Icons.check_circle, color: Colors.white),
  //     );
  //   } else {
  //     Get.snackbar(
  //       'Error',
  //       'Failed to block ${app.appName ?? app.packageName}. Check permissions.',
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //       snackPosition: SnackPosition.BOTTOM,
  //       icon: const Icon(Icons.error, color: Colors.white),
  //     );
  //   }
  // }
  //
  // Future<void> _unblockApp(
  //   AppUsageInfo app,
  //   BlockingRulesController blockingController,
  // ) async {
  //
  //   if (app.packageName == null || app.packageName!.isEmpty) {
  //     Get.snackbar(
  //       'Error',
  //       'Cannot unblock app: Package name not found',
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //       snackPosition: SnackPosition.BOTTOM,
  //     );
  //     return;
  //   }
  //
  //   final success = await blockingController.manuallyUnblockApp(app.packageName!);
  //
  //   if (success) {
  //     Get.snackbar(
  //       'Success',
  //       '${app.appName ?? app.packageName} has been unblocked',
  //       backgroundColor: Colors.green,
  //       colorText: Colors.white,
  //       snackPosition: SnackPosition.BOTTOM,
  //       icon: const Icon(Icons.check_circle, color: Colors.white),
  //     );
  //   } else {
  //     Get.snackbar(
  //       'Error',
  //       'Failed to unblock ${app.appName ?? app.packageName}. Check permissions.',
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //       snackPosition: SnackPosition.BOTTOM,
  //       icon: const Icon(Icons.error, color: Colors.white),
  //     );
  //   }
  // }

  // void _showAppDetails(BuildContext context, AppUsageInfo app) {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (context) => Container(
  //       padding: const EdgeInsets.all(16),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             app.appName ?? 'Unknown App',
  //             style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  //           ),
  //           const SizedBox(height: 16),
  //           Text('Package: ${app.packageName}'),
  //           Text(
  //             'First Time: ${DataHelper.formatDateTime(app.firstTimeStamp)}',
  //           ),
  //           Text('Last Time: ${DataHelper.formatDateTime(app.lastTimeStamp)}'),
  //           Text(
  //             'Total Time: ${DataHelper.formatDuration(Duration(milliseconds: app.totalTimeInForeground ?? 0))}',
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // class AppListPage extends StatelessWidget {
  //   const AppListPage({super.key});
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     final UsageController usageController = Get.find<UsageController>();
  //
  //     return Scaffold(
  //       backgroundColor: Colors.grey[50],
  //       appBar: const CustomAppBar(title: 'App Usage'),
  //       body: Obx(
  //         () => ListView.builder(
  //           shrinkWrap: true,
  //           itemCount: usageController.appsUsageList.length,
  //           itemBuilder: (context, index) {
  //             final app = usageController.appsUsageList[index];
  //             final duration = Duration(
  //               milliseconds: app.totalTimeInForeground ?? 0,
  //             );
  //             return Container(
  //               padding: const EdgeInsets.symmetric(vertical: 4),
  //               margin: EdgeInsets.only(left: 12.sp, right: 12.sp, bottom: 12.sp),
  //               decoration: BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.circular(16),
  //                 // border: Border.all(color: Colors.blue.withOpacity(0.2)),
  //                 boxShadow: [
  //                   BoxShadow(
  //                     color: Colors.grey.withOpacity(0.2),
  //                     spreadRadius: 1,
  //                     blurRadius: 4,
  //                     offset: const Offset(0, 2),
  //                   ),
  //                 ],
  //               ),
  //               child: ListTile(
  //                 leading: const Icon(Icons.android, size: 40),
  //                 title: Text(
  //                   app.appName ?? 'Unknown App',
  //                   style: const TextStyle(fontWeight: FontWeight.bold),
  //                 ),
  //                 subtitle: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Text('Usage: ${_formatDuration(duration)}'),
  //                     Text(
  //                       'Launches: ${app.totalTimeInForeground != null ? 1 : 0}',
  //                     ),
  //                   ],
  //                 ),
  //                 contentPadding: EdgeInsets.only(left: 12),
  //                 trailing: IconButton(
  //                   padding: EdgeInsets.zero,
  //                   icon: const Icon(Icons.more_vert),
  //                   onPressed: () {
  //                     // Show app details
  //                     _showAppDetails(context, app);
  //                   },
  //                 ),
  //               ),
  //             );
  //           },
  //         ),
  //       ),
  //     );
  //   }
  //
  //   void _showAppDetails(BuildContext context, AppUsageInfo app) {
  //     showModalBottomSheet(
  //       context: context,
  //       builder: (context) => Container(
  //         padding: const EdgeInsets.all(16),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Text(
  //               app.appName ?? 'Unknown App',
  //               style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  //             ),
  //             const SizedBox(height: 16),
  //             Text('Package: ${app.packageName}'),
  //             Text('First Time: ${_formatDateTime(app.firstTimeStamp)}'),
  //             Text('Last Time: ${_formatDateTime(app.lastTimeStamp)}'),
  //             Text(
  //               'Total Time: ${_formatDuration(Duration(milliseconds: app.totalTimeInForeground ?? 0))}',
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   }
  //
  //   String _formatDuration(Duration duration) {
  //     String twoDigits(int n) => n.toString().padLeft(2, '0');
  //     String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
  //     String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
  //     return '${duration.inHours}:$twoDigitMinutes:$twoDigitSeconds';
  //   }
  //
  //   String _formatDateTime(int? timestamp) {
  //     if (timestamp == null) return 'Unknown';
  //     return DateTime.fromMillisecondsSinceEpoch(timestamp).toString();
  //   }
  // }
  Widget mainWidget(Widget child, {Color? usedColor}) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      padding: EdgeInsets.all(0.sp),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: usedColor ?? Color(0xFF0498EC)),
          borderRadius: BorderRadius.circular(15.r),
        ),
        shadows: [
          BoxShadow(
            color: usedColor ?? Color(0xFF0498EC).withOpacity(0.25),
            blurRadius: 2,
            offset: Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget subWidget(
    String title,
    IconData iconData,
    Widget content,
    bool initiallyExpanded, {
    Color? usedColor,
  }) {
    return ExpansionWidget(
      initiallyExpanded: initiallyExpanded,
      titleBuilder: (double animationValue, _, bool isExpaned, toggleFunction) {
        return InkWell(
          onTap: () => toggleFunction(animated: false),
          child: Container(
            color: Colors.transparent,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  left: null,
                  child: Container(
                    width: 50.w,
                    color: Colors.transparent,
                    child: Center(
                      child: Transform.rotate(
                        angle: math.pi * animationValue,
                        child: Icon(
                          Icons.keyboard_arrow_down_sharp,
                          size: 28.sp,
                          color: usedColor ?? Color(0xff0498EB) /*isExpaned
                                  ? AppColors.darkTextColor
                                  : AppColors.whiteColor*/, //.darkTextColor, //Color(0xFF2AB7AE),
                        ),
                      ),
                    ),
                  ),
                ),
                ListTile(
                  dense: true,
                  title: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 4.0.h,
                      horizontal: 8.w,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 1,
                          child: Icon(
                            iconData,
                            color: usedColor ?? Color(0xff0498EB),
                            size: 26.h, //imgSize.h,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          flex: 9,
                          child: Text(
                            title.tr,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 20.sp,
                              color: usedColor ?? Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      content: Container(
        margin: EdgeInsets.symmetric(horizontal: 12.w),
        width: double.infinity,
        padding: EdgeInsets.only(bottom: 12.h),
        child: content,
      ),
    );
  }
}
