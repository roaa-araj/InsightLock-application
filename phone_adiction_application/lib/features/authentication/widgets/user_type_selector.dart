import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../models/user_models.dart';
import '../controllers/auth_controller.dart';

class UserTypeSelector extends StatelessWidget {
  final AuthController controller;

  const UserTypeSelector({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          _buildUserTypeCard(
            userType: UserType.child,
            title: 'Child Account',
            description: 'For children (requires PIN)',
            icon: Icons.child_care,
            color: Colors.orange,
          ),
          SizedBox(height: 12.h),
          _buildUserTypeCard(
            userType: UserType.personal,
            title: 'Personal Account',
            description: 'For users who want to monitor their own activity',
            icon: Icons.person,
            color: Colors.green,
            disabled: false,
          ),
        ],
      ),
    );
  }

  Widget _buildUserTypeCard({
    required UserType userType,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    bool disabled = false,
  }) {
    final isSelected = controller.selectedUserType.value == userType;
    
    return GestureDetector(
      onTap: disabled ? null : () => controller.setUserType(userType),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: disabled
              ? Colors.grey[100]
              : isSelected
                  ? color.withOpacity(0.1)
                  : Colors.white,
          border: Border.all(
            color: disabled
                ? Colors.grey[300]!
                : isSelected
                    ? color
                    : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: disabled
                    ? Colors.grey[300]
                    : isSelected
                        ? color
                        : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                icon,
                size: 24.sp,
                color: disabled
                    ? Colors.grey[500]
                    : isSelected
                        ? Colors.white
                        : color,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: disabled ? Colors.grey[500] : Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: disabled ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                size: 24.sp,
                color: color,
              ),
          ],
        ),
      ),
    );
  }
}