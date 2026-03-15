import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:luxury_flash_drop/core/theme/app_theme.dart';

class SectionDivider extends StatelessWidget {
  final String label;
  const SectionDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textMuted,
            fontSize: 9.sp,
            letterSpacing: 3,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Container(
            height: 0.5,
            color: AppTheme.border,
          ),
        ),
      ],
    );
  }
}