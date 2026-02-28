// // Debug script to test the AI model classification
// import 'dart:io';
// import 'lib/services/ai_model_integration_service.dart';
//
// void main() async {
//   print("=== AI Model Debug Analysis ===\n");
//
//   final service = AIModelIntegrationService();
//   await service.onInit();
//
//   // Test with different user patterns
//   final testCases = [
//     {
//       'name': 'Light User Pattern',
//       'features': [2.0, 15.0, 30.0, 0.1, 0.2, 0.4, 0.3, 0.1, 0.1, 0.3]
//     },
//     {
//       'name': 'Moderate User Pattern',
//       'features': [4.0, 20.0, 35.0, 0.15, 0.25, 0.35, 0.25, 0.2, 0.15, 0.25]
//     },
//     {
//       'name': 'Heavy User Pattern',
//       'features': [7.0, 30.0, 45.0, 0.2, 0.3, 0.3, 0.2, 0.3, 0.25, 0.15]
//     },
//     {
//       'name': 'Addictive User Pattern',
//       'features': [10.0, 40.0, 60.0, 0.25, 0.35, 0.25, 0.15, 0.4, 0.35, 0.1]
//     },
//   ];
//
//   for (final testCase in testCases) {
//     print("--- Testing: ${testCase['name']} ---");
//     print("Input features: ${testCase['features']}");
//
//     try {
//       final result = await service.classifyBehavior(testCase['features'] as List<double>);
//       print("Classification result: $result");
//
//       // Test model details
//       final modelTest = await service.testModel();
//       print("Model test: ${modelTest}");
//
//     } catch (e) {
//       print("Error: $e");
//     }
//     print("");
//   }
//
//   exit(0);
// }