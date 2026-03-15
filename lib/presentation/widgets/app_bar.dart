import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:luxury_flash_drop/core/theme/app_theme.dart';

class ProductAppBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 52.h,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 36.w,
              height: 36.h,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 14.r,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const Spacer(),
          // Brand logo text
          Text(
            'VAULT',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14.sp,
              letterSpacing: 5,
              fontWeight: FontWeight.w300,
            ),
          ),
          const Spacer(),
          // Wishlist
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 36.w,
              height: 36.h,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 16.r,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}