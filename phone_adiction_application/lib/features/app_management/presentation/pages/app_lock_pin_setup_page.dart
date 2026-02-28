import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/models/user_models.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../services/app_lock_method_channel.dart';
import '../../../authentication/services/auth_service.dart';

// import '../services/app_lock_method_channel.dart';
// import '../services/app_blocking_service.dart';

class AppLockPinSetupPage extends StatefulWidget {
  const AppLockPinSetupPage({Key? key}) : super(key: key);

  @override
  State<AppLockPinSetupPage> createState() => _AppLockPinSetupPageState();
}

class _AppLockPinSetupPageState extends State<AppLockPinSetupPage> {
  final PinInputController _pinController = PinInputController();
  final PinInputController _confirmPinController = PinInputController();
  final AuthService authService = Get.find<AuthService>();

  bool get isChildUser =>
      authService.currentUser.value!.userType == UserType.child;

  String? get _instructionMessage {
    if (isChildUser) {
      return "This application is locked until your parents enter the PIN.\n"
          "Ask them to unlock it for you.";
    } else {
      return "Application is locked because you've exceeded your daily goal and limits.\n"
          "Please take a rest for a while.\n\n"
          "You can find the PIN in your settings page.";
    }
  }

  String _currentPin = "";
  String _confirmPin = "";
  bool _showConfirm = false;
  bool _isLoading = false;
  String? _errorMessage;

  final AppLockMethodChannel _methodChannel = Get.find<AppLockMethodChannel>();

  @override
  void initState() {
    super.initState();
    // Check if PIN is already set
    if (_methodChannel.currentPin.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.dialog(
          AlertDialog(
            title: const Text('PIN Already Set'),
            content: const Text(
              'You already have a PIN configured. Do you want to change it?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back();
                  Get.back(); // Exit PIN setup page
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  // Continue with changing PIN
                },
                child: const Text('Change PIN'),
              ),
            ],
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    //  _pinController.dispose();
    // _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _handlePinComplete(String pin) async {
    if (!_showConfirm) {
      // First PIN entry
      setState(() {
        _currentPin = pin;
        _showConfirm = true;
        _errorMessage = null;
      });
    } else {
      // Confirm PIN entry
      if (pin == _currentPin) {
        // PINs match, save it
        setState(() {
          _isLoading = true;
          _errorMessage = null;
        });

        final success = await _methodChannel.setPin(pin);

        if (success) {
          Get.snackbar(
            'Success',
            'PIN has been set successfully',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );

          // Go back after short delay
          await Future.delayed(const Duration(milliseconds: 500));
          Get.back(result: true);
        } else {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Failed to set PIN. Please try again.';
            _showConfirm = false;
            _pinController.clear();
            _confirmPinController.clear();
          });
        }
      } else {
        // PINs don't match
        setState(() {
          _errorMessage = 'PINs do not match. Please try again.';
          _showConfirm = false;
          _currentPin = "";
          _pinController.clear();
          _confirmPinController.clear();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set App Lock PIN'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              // Lock Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_outline,
                  size: 64,
                  color: Theme.of(context).primaryColor,
                ),
              ),

              const SizedBox(height: 32),

              // Title
              Text(
                _showConfirm ? 'Confirm Your PIN' : 'Create a PIN',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              Text(
                _showConfirm
                    ? 'Enter the same PIN to confirm'
                    : 'Enter a 4-6 digit PIN to secure your blocked apps',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),

              const SizedBox(height: 40),

              // PIN Input
              if (!_isLoading) ...[
                MaterialPinField(
                  length: 6,
                  pinController: _showConfirm
                      ? _confirmPinController
                      : _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  onCompleted: _handlePinComplete,
                  onChanged: (value) {
                    setState(() {
                      _errorMessage = null;
                    });
                  },
                  theme: MaterialPinTheme(
                    shape: MaterialPinShape.outlined,
                    cellSize: Size(56, 64),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                // PinCodeTextField(
                //   appContext: context,
                //   length: 6,
                //   controller: _showConfirm
                //       ? _confirmPinController
                //       : _pinController,
                //   obscureText: true,
                //   animationType: AnimationType.fade,
                //   keyboardType: TextInputType.number,
                //   pinTheme: PinTheme(
                //     shape: PinCodeFieldShape.box,
                //     borderRadius: BorderRadius.circular(10),
                //     fieldHeight: 60,
                //     fieldWidth: 50,
                //     activeFillColor: Colors.white,
                //     inactiveFillColor: Colors.white,
                //     selectedFillColor: Colors.white,
                //     activeColor: Theme
                //         .of(context)
                //         .primaryColor,
                //     inactiveColor: Colors.grey[300]!,
                //     selectedColor: Theme
                //         .of(context)
                //         .primaryColor,
                //   ),
                //   animationDuration: const Duration(milliseconds: 300),
                //   enableActiveFill: true,
                //   onCompleted: _handlePinComplete,
                //   onChanged: (value) {
                //     setState(() {
                //       _errorMessage = null;
                //     });
                //   },
                // ),
              ] else ...[
                const CircularProgressIndicator(),
              ],

              const SizedBox(height: 20),

              // Error Message
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[300]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),

              // Info box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.blue[700],
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Important',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[900],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• This PIN will be required to unlock blocked apps\n'
                      '• Choose a PIN you\'ll remember\n'
                      '• PIN should be 4-6 digits',
                      style: TextStyle(fontSize: 13, color: Colors.blue[900]),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Reset Button
              if (_showConfirm && !_isLoading)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _showConfirm = false;
                      _currentPin = "";
                      _pinController.clear();
                      _confirmPinController.clear();
                      _errorMessage = null;
                    });
                  },
                  child: const Text('Start Over'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
