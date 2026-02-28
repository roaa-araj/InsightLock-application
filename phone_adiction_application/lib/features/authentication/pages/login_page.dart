// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:phone_adiction_application/core/navigation/app_routes.dart';
//
// import '../controllers/auth_controller.dart';
// import '../widgets/custom_text_field.dart';
//
// class LoginPage extends StatelessWidget {
//   const LoginPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final AuthController controller = Get.put(AuthController());
//
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Color(0xFF667EEA), Color(0xFF5CC2F2)],
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             padding: EdgeInsets.all(24.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(height: 40.h),
//                 _buildHeader(),
//                 SizedBox(height: 40.h),
//                 _buildForm(controller, context),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeader() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Welcome Back',
//           style: TextStyle(
//             fontSize: 28.sp,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         SizedBox(height: 8.h),
//         Text(
//           'Login to your account',
//           style: TextStyle(fontSize: 16.sp, color: Colors.white70),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildForm(AuthController controller, BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(24.w),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20.r),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Form(
//         key: controller.loginFormKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             CustomTextField(
//               controller: controller.emailController,
//               label: 'Email Address',
//               keyboardType: TextInputType.emailAddress,
//               prefixIcon: Icons.email,
//               validator: controller.validateEmail,
//             ),
//             SizedBox(height: 16.h),
//             CustomTextField(
//               controller: controller.passwordController,
//               label: 'Password',
//               prefixIcon: Icons.lock,
//               obscureText: true,
//               validator: controller.validatePassword,
//             ),
//             SizedBox(height: 32.h),
//             SizedBox(
//               width: double.infinity,
//               child: Obx(
//                 () => ElevatedButton(
//                   onPressed: controller.isLoading.value
//                       ? null
//                       : () => controller.login(),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF667EEA),
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(vertical: 16.h),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12.r),
//                     ),
//                     elevation: 2,
//                   ),
//                   child: controller.isLoading.value
//                       ? SizedBox(
//                           height: 20.h,
//                           width: 20.w,
//                           child: const CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(
//                               Colors.white,
//                             ),
//                           ),
//                         )
//                       : Text(
//                           'Login',
//                           style: TextStyle(
//                             fontSize: 16.sp,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                 ),
//               ),
//             ),
//             SizedBox(height: 16.h),
//             Center(
//               child: TextButton(
//                 onPressed: () => Get.toNamed(AppRoutes.createAccount),
//                 child: Text(
//                   'Don\'t have an account? Create one',
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     color: const Color(0xFF667EEA),
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
