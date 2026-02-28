import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phone_adiction_application/core/navigation/app_routes.dart';
import '../../../models/user_models.dart';
import '../controllers/auth_controller.dart';
import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/user_type_selector.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.put(AuthController());

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF667EEA), Color(0xFF5CC2F2)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),
                _buildHeader(),
                SizedBox(height: 40.h),
                _buildForm(controller),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row(
        //   children: [
        //     Icon(
        //       Icons.phone_android,
        //       size: 40.sp,
        //       color: Colors.white,
        //     ),
        //     SizedBox(width: 12.w),
        //     Expanded(
        //       child: Column(
        //         crossAxisAlignment: CrossAxisAlignment.start,
        //         children: [
        //           Text(
        //             'Phone Addiction Monitor',
        //             style: TextStyle(
        //               fontSize: 20.sp,
        //               fontWeight: FontWeight.bold,
        //               color: Colors.white,
        //             ),
        //           ),
        //           Text(
        //             'Digital Wellbeing',
        //             style: TextStyle(
        //               fontSize: 14.sp,
        //               color: Colors.white70,
        //             ),
        //           ),
        //         ],
        //       ),
        //     ),
        //   ],
        // ),
        // SizedBox(height: 32.h),
        Text(
          'Create Your Account',
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Enter your personal information to get started',
          style: TextStyle(fontSize: 16.sp, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildForm(AuthController controller) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPersonalInfoSection(controller),
            SizedBox(height: 18.h),
            _buildAccountTypeSection(controller),
            SizedBox(height: 18.h),
            _buildPinSection(controller),
            SizedBox(height: 18.h),
            _buildRegisterButton(controller),
            SizedBox(height: 16.h),
            _buildLoginOption(),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoSection(AuthController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Personal Information',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 16.h),

        CustomTextField(
          controller: controller.firstNameController,
          label: 'First Name',
          validator: controller.validateFirstName,
          prefixIcon: Icons.person,
        ),
        SizedBox(height: 2.h),
        CustomTextField(
          controller: controller.lastNameController,
          label: 'Last Name',
          validator: controller.validateLastName,
          prefixIcon: Icons.person_outline,
        ),

        SizedBox(height: 2.h),
        CustomTextField(
          controller: controller.emailController,
          label: 'Email Address',
          validator: controller.validateEmail,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.email,
        ),
        SizedBox(height: 2.h),
        _buildDateOfBirthField(controller),
      ],
    );
  }

  Widget _buildDateOfBirthField(AuthController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date of Birth',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8.h),
        Obx(
          () => InkWell(
            onTap: () => controller.selectDate(Get.context!),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 20.sp,
                    color: Colors.grey[600],
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      controller.selectedDate.value != null
                          ? DateFormat(
                              'MMM dd, yyyy',
                            ).format(controller.selectedDate.value!)
                          : 'Select your date of birth',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: controller.selectedDate.value != null
                            ? Colors.grey[800]
                            : Colors.grey[500],
                      ),
                    ),
                  ),
                  if (controller.selectedDate.value != null)
                    Obx(
                      () => Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: controller.isAdult.value
                              ? Colors.green
                              : Colors.orange,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          controller.isAdult.value ? '18+' : 'Under 18',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (controller.showDobError.value &&
            controller.validateDateOfBirth() != null)
          Padding(
            padding: EdgeInsets.only(top: 8.h, left: 12.w),
            child: Text(
              controller.validateDateOfBirth()!,
              style: TextStyle(fontSize: 12.sp, color: Colors.red),
            ),
          ),
      ],
    );
  }

  Widget _buildAccountTypeSection(AuthController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account Type',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 16.h),
        UserTypeSelector(controller: controller),
      ],
    );
  }

  Widget _buildPinSection(AuthController controller) {
    return Obx(
      () => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
       // height: controller.selectedUserType.value == UserType.child ? null : 0,
        child: controller.selectedUserType.value == UserType.child
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create 6-digit PIN',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'This PIN will be required to unlock blocked apps.',
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 16.h),
                  CustomTextField(
                    controller: controller.pinController,
                    label: '6-digit PIN',
                    validator: controller.validatePin,
                    prefixIcon: Icons.lock,
                    hintText: 'Enter 6-digit PIN',
                    obscureText: true,
                    maxLength: 6,
                    keyboardType: TextInputType.number,
                  ),
                ],
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildRegisterButton(AuthController controller) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.register,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF667EEA),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            elevation: 2,
          ),
          child: controller.isLoading.value
              ? SizedBox(
                  height: 20.h,
                  width: 20.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildLoginOption() {
    final AuthService authService = Get.find<AuthService>();
    final hasExistingUsers = authService.getAllUsers().isNotEmpty;

    return Column(
      children: [
        if (hasExistingUsers)
          Center(
            child: TextButton(
              onPressed: () => Get.offNamed(AppRoutes.userSelection),
              child: Text(
                'Back to Account Selection',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF667EEA),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        if (hasExistingUsers) SizedBox(height: 8.h),
        Center(
          child: Text(
            hasExistingUsers
                ? 'Or create a new account above'
                : 'Create your first account above',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
          ),
        ),
      ],
    );
  }
}
