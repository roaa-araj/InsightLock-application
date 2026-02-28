// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
//
// class ForegroundDetector {
//   static const _channel = MethodChannel('com.example.phone_adiction_application/foreground_detector');
//
//   static Future<String?> getCurrentForegroundPackage() async {
//     try {
//       return await _channel.invokeMethod<String>('getForegroundApp');
//     } catch (e) {
//       debugPrint('Foreground detection error: $e');
//       return null;
//     }
//   }
// }