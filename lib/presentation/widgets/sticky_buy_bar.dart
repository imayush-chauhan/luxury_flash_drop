import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/providers/flash_drop_providers.dart';
import 'button/hold_to_secure_button.dart';

class StickyBuyBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final priceAsync = ref.watch(livePriceProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.background,
        border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
          child: Row(
            children: [
              // Price summary
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CURRENT ASK',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 8.sp,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  priceAsync.when(
                    data: (tick) => TweenAnimationBuilder<double>(
                      tween: Tween(begin: tick.price - 100, end: tick.price),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => Text(
                        '\$${v.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w300,
                          fontFamily: 'Cormorant Garamond',
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    loading: () => const Text('—', style: TextStyle(color: AppTheme.textMuted)),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
              SizedBox(width: 20.w),
              // Buy button
              Expanded(
                child: HoldToSecureButton(
                  onSuccess: () {
                    HapticFeedback.heavyImpact();
                    _showConfirmationSheet(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showConfirmationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w, height: 4.h,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 24.h),
            Icon(Icons.check_circle_outline, color: AppTheme.priceUp, size: 48.r),
            SizedBox(height: 16.h),
            Text(
              'Drop Secured!',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 24.sp,
                fontWeight: FontWeight.w300,
                fontFamily: 'Cormorant Garamond',
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Your position has been locked in.\nA payment link will be sent to your email.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, height: 1.5, fontSize: 13.sp),
            ),
            SizedBox(height: 28.h),
          ],
        ),
      ),
    );
  }
}