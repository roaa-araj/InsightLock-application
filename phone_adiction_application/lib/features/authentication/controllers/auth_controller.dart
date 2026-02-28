import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/core/navigation/app_routes.dart';
import '../../../models/user_models.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // Form controllers
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();

  // Removed parentUUIDController
  final pinController = TextEditingController();

  // Reactive variables
  final selectedDate = Rx<DateTime?>(null);
  final selectedUserType = Rx<UserType>(UserType.child);
  final isLoading = Rx<bool>(false);
  final isAdult = Rx<bool>(false);
  final showParentFields = Rx<bool>(false);
  final generatedParentUUID = Rx<String?>(null);

  // Form key
  final formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    selectedDate.listen(_onDateChanged);
    //selectedUserType.listen(_onUserTypeChanged);
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    pinController.dispose();
    super.onClose();
  }

  void _onDateChanged(DateTime? date) {
    if (date != null) {
      final today = DateTime.now();
      final age = today.year - date.year;
      final actualAge =
          today.month < date.month ||
              (today.month == date.month && today.day < date.day)
          ? age - 1
          : age;

      isAdult.value = actualAge >= 18;

      // Only adults can be parents
      // if (!isAdult.value && selectedUserType.value == UserType.parent) {
      //   selectedUserType.value = UserType.child;
      // }
    }
  }

  // void _onUserTypeChanged(UserType type) {
  //   showParentFields.value = type == UserType.parent && isAdult.value;
  // }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 100)),
      lastDate: DateTime.now(),
      helpText: 'Select your date of birth',
      cancelText: 'Cancel',
      confirmText: 'OK',
    );

    if (picked != null) {
      selectedDate.value = picked;
    }
  }

  void setUserType(UserType type) {
    // Only allow parent selection for adults
    // if (type == UserType.parent && !isAdult.value) {
    //   Get.snackbar(
    //     'Age Restriction',
    //     'You must be 18 or older to create a parent account.',
    //     snackPosition: SnackPosition.BOTTOM,
    //     backgroundColor: Colors.orange,
    //     colorText: Colors.white,
    //   );
    //   return;
    // }
    selectedUserType.value = type;
  }

  String? validateFirstName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'First name is required';
    }
    if (value.trim().length < 2) {
      return 'First name must be at least 2 characters';
    }
    return null;
  }

  String? validateLastName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Last name is required';
    }
    if (value.trim().length < 2) {
      return 'Last name must be at least 2 characters';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  String? validatePin(String? value) {
    if (selectedUserType.value == UserType.child) {
      if (value == null || value.trim().isEmpty) {
        return 'PIN is required for child accounts';
      }
      if (value.trim().length != 6 || int.tryParse(value.trim()) == null) {
        return 'PIN must be exactly 6 digits';
      }
    }
    return null;
  }

  var showDobError = false.obs;

  String? validateDateOfBirth() {
    if (selectedDate.value == null) {
      return 'Date of birth is required';
    }

    final today = DateTime.now();
    if (selectedDate.value!.isAfter(today)) {
      return 'Date of birth cannot be in the future';
    }

    final age = today.year - selectedDate.value!.year;
    if (age > 120) {
      return 'Please enter a valid date of birth';
    }

    return null;
  }

  Future<void> register() async {
    try {
      if (!formKey.currentState!.validate() || selectedDate.value == null) {
        Get.snackbar(
          'Validation Error',
          'Please fill in all required fields correctly',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        if (selectedDate.value == null) {
          showDobError.value = true;
        }
        return;
      }

      isLoading.value = true;

      String? pinHash;
      if (selectedUserType.value == UserType.child) {
        final pin = pinController.text.trim();
        if (pin.length != 6 || int.tryParse(pin) == null) {
          isLoading.value = false;
          Get.snackbar(
            'PIN Error',
            'PIN must be exactly 6 digits',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }
        // pinHash = _sha256(pin);
       // pinHash = DataHelper.sha256Pin(pin);
      }

      final user = await _authService.registerUser(
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim(),
        dateOfBirth: selectedDate.value!,
        userType: selectedUserType.value,
        pinHash: pinController.text.trim(),
      );

      await _authService.loginUser(user.id);



     Get.offAllNamed(AppRoutes.mainPage);

      Get.snackbar(
        'Success',
        'Account created successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _showParentUUIDDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.family_restroom, size: 48, color: Colors.blue),
              const SizedBox(height: 16),
              const Text(
                'Parent Account Created!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Share this code with your child to link their account:',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  children: [
                    SelectableText(
                      generatedParentUUID.value ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: generatedParentUUID.value ?? ''),
                        );
                        Get.snackbar(
                          'Copied',
                          'Parent code copied to clipboard',
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 2),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy Code'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.back();
                    Get.offAllNamed(AppRoutes.mainPage);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Continue to Dashboard'),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  void clearForm() {
    firstNameController.clear();
    lastNameController.clear();
    emailController.clear();
    pinController.clear();
    //parentUUIDController.clear();
    selectedDate.value = null;
    selectedUserType.value = UserType.child;
    isAdult.value = false;
    showParentFields.value = false;
    generatedParentUUID.value = null;
  }
}
