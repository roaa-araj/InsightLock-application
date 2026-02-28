// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:phone_adiction_application/services/app_blocking_service.dart';
// import 'package:phone_adiction_application/services/app_lock_method_channel.dart';
// import 'package:phone_adiction_application/services/app_lock_permissions_helper.dart';
// import 'package:phone_adiction_application/features/app_management/presentation/pages/app_lock_pin_setup_page.dart';
//
// /// Example widget showing how to integrate app locking into your UI
// /// This can be added to your app list, settings, or blocking rules screens
// class AppLockingExample extends StatelessWidget {
//   final String packageName;
//   final String appName;
//   final bool isCurrentlyBlocked;
//
//   const AppLockingExample({
//     Key? key,
//     required this.packageName,
//     required this.appName,
//     this.isCurrentlyBlocked = false,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//    // final appBlockingService = Get.find<AppBlockingService>();
//     final appBlockingService = Get.put(AppBlockingService());
//     final methodChannel = Get.put(AppLockMethodChannel());
//     //final methodChannel = Get.find<AppLockMethodChannel>();
//
//     return Card(
//       margin: const EdgeInsets.all(16),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // App Info
//             Row(
//               children: [
//                 Icon(Icons.apps, size: 40),
//                 SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         appName,
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Text(
//                         packageName,
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//
//             SizedBox(height: 16),
//             Divider(),
//             SizedBox(height: 16),
//
//             // Block/Unblock Button
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 onPressed: () => isCurrentlyBlocked
//                     ? _handleUnblock(context, appBlockingService)
//                     : _handleBlock(context, appBlockingService, methodChannel),
//                 icon: Icon(
//                   isCurrentlyBlocked ? Icons.lock_open : Icons.lock,
//                 ),
//                 label: Text(
//                   isCurrentlyBlocked ? 'Unblock Application' : 'Block Application',
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: isCurrentlyBlocked ? Colors.green : Colors.red,
//                   foregroundColor: Colors.white,
//                   padding: EdgeInsets.symmetric(vertical: 12),
//                 ),
//               ),
//             ),
//
//             SizedBox(height: 12),
//
//             // Status indicator
//             Obx(() => Container(
//               padding: EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: methodChannel.isLockingActive
//                     ? Colors.green[50]
//                     : Colors.grey[100],
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(
//                   color: methodChannel.isLockingActive
//                       ? Colors.green[300]!
//                       : Colors.grey[300]!,
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     methodChannel.isLockingActive
//                         ? Icons.check_circle
//                         : Icons.info,
//                     size: 16,
//                     color: methodChannel.isLockingActive
//                         ? Colors.green[700]
//                         : Colors.grey[700],
//                   ),
//                   SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       methodChannel.isLockingActive
//                           ? 'Locking service is active'
//                           : 'Locking service is inactive',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: methodChannel.isLockingActive
//                             ? Colors.green[900]
//                             : Colors.grey[700],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             )),
//           ],
//         ),
//       ),
//     );
//   }
//
//   /// Handle blocking an app
//   Future<void> _handleBlock(
//     BuildContext context,
//     AppBlockingService appBlockingService,
//     AppLockMethodChannel methodChannel,
//   ) async
//   {
//     // Step 1: Check if PIN is set
//     if (!appBlockingService.hasPinSet) {
//       // Show dialog
//       final shouldSetPin = await Get.dialog<bool>(
//         AlertDialog(
//           title: Text('PIN Required'),
//           content: Text(
//             'You need to set a PIN before you can block apps. '
//             'This PIN will be required to unlock blocked apps.',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Get.back(result: false),
//               child: Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: () => Get.back(result: true),
//               child: Text('Set PIN'),
//             ),
//           ],
//         ),
//       );
//
//       if (shouldSetPin != true) return;
//
//       // Navigate to PIN setup
//       final pinSet = await Get.to(() => AppLockPinSetupPage());
//       if (pinSet != true) return;
//     }
//
//     // Step 2: Check permissions
//     final hasPermissions = await appBlockingService.hasBlockingPermissions();
//     if (!hasPermissions) {
//       final granted = await AppLockPermissionsHelper.checkAndRequestPermissions(context);
//       if (!granted) {
//         Get.snackbar(
//           'Permissions Required',
//           'App locking requires overlay and usage stats permissions',
//           backgroundColor: Colors.orange,
//           colorText: Colors.white,
//         );
//         return;
//       }
//     }
//
//     // Step 3: Enable blocking if not active
//     if (!appBlockingService.isBlockingActive) {
//       final enabled = await appBlockingService.enableBlocking();
//       if (!enabled) {
//         Get.snackbar(
//           'Error',
//           'Failed to enable app blocking',
//           backgroundColor: Colors.red,
//           colorText: Colors.white,
//         );
//         return;
//       }
//     }
//
//     // Step 4: Block the app
//     final success = await appBlockingService.blockSpecificApp(packageName);
//
//     if (success) {
//       Get.snackbar(
//         'Success',
//         '$appName has been blocked',
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//         duration: Duration(seconds: 2),
//       );
//     } else {
//       Get.snackbar(
//         'Error',
//         'Failed to block $appName',
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     }
//   }
//
//   /// Handle unblocking an app
//   Future<void> _handleUnblock(
//     BuildContext context,
//     AppBlockingService appBlockingService,
//   ) async
//   {
//     // Confirm unblock
//     final confirm = await Get.dialog<bool>(
//       AlertDialog(
//         title: Text('Unblock Application?'),
//         content: Text('Are you sure you want to unblock $appName?'),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(result: false),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () => Get.back(result: true),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.green,
//             ),
//             child: Text('Unblock'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirm != true) return;
//
//     // Unblock the app
//     final success = await appBlockingService.unblockSpecificApp(packageName);
//
//     if (success) {
//       Get.snackbar(
//         'Success',
//         '$appName has been unblocked',
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//         duration: Duration(seconds: 2),
//       );
//     } else {
//       Get.snackbar(
//         'Error',
//         'Failed to unblock $appName',
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     }
//   }
// }
//
// /// Example: Simple page showing how to use the app locking system
// class AppLockingDemoPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('App Locking Demo'),
//       ),
//       body: ListView(
//         children: [
//           // Example with Instagram
//           AppLockingExample(
//             packageName: 'com.instagram.android',
//             appName: 'Instagram',
//             isCurrentlyBlocked: false,
//           ),
//
//           // Example with Facebook
//           AppLockingExample(
//             packageName: 'com.facebook.katana',
//             appName: 'Facebook',
//             isCurrentlyBlocked: false,
//           ),
//
//           // Example with TikTok
//           AppLockingExample(
//             packageName: 'com.zhiliaoapp.musically',
//             appName: 'TikTok',
//             isCurrentlyBlocked: false,
//           ),
//
//           // Settings Card
//           Card(
//             margin: EdgeInsets.all(16),
//             child: Padding(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'App Lock Settings',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   ListTile(
//                     leading: Icon(Icons.pin),
//                     title: Text('Change PIN'),
//                     trailing: Icon(Icons.chevron_right),
//                     onTap: () => Get.to(() => AppLockPinSetupPage()),
//                   ),
//                   ListTile(
//                     leading: Icon(Icons.security),
//                     title: Text('Permission Status'),
//                     trailing: Icon(Icons.chevron_right),
//                     onTap: () => AppLockPermissionsHelper.showPermissionStatus(),
//                   ),
//                   ListTile(
//                     leading: Icon(Icons.stop),
//                     title: Text('Disable All Blocking'),
//                     trailing: Icon(Icons.chevron_right),
//                     onTap: () async {
//                       final service = Get.find<AppBlockingService>();
//                       await service.disableBlocking();
//                       Get.snackbar(
//                         'Disabled',
//                         'All app blocking has been disabled',
//                         backgroundColor: Colors.orange,
//                         colorText: Colors.white,
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
