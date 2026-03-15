import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/providers/flash_drop_providers.dart';

final _priceFormatter = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
final _multiplierFormatter = NumberFormat('0.00×');

class LivePriceDisplay extends ConsumerStatefulWidget {
  const LivePriceDisplay({super.key});

  @override
  ConsumerState<LivePriceDisplay> createState() => _LivePriceDisplayState();
}

class _LivePriceDisplayState extends ConsumerState<LivePriceDisplay> {
  double? _previousPrice;
  bool _isUp = true;

  @override
  Widget build(BuildContext context) {
    final priceAsync = ref.watch(livePriceProvider);

    return priceAsync.when(
      loading: () => const _PricePlaceholder(),
      error: (_, __) => const _PricePlaceholder(),
      data: (tick) {
        final isUp = _previousPrice == null || tick.price >= _previousPrice!;

        // Update previous price after build
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() {
            _previousPrice = tick.price;
            _isUp = isUp;
          });
        });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Animated price number
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: _previousPrice ?? tick.price,
                    end: tick.price,
                  ),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return Text(
                      _priceFormatter.format(value),
                      style: TextStyle(
                        fontSize: 42.sp,
                        fontWeight: FontWeight.w300,
                        color: AppTheme.textPrimary,
                        fontFamily: 'Cormorant Garamond',
                        letterSpacing: -1.5,
                        height: 1.0,
                      ),
                    );
                  },
                ),
                SizedBox(width: 12.w),
                // Up/down indicator with animation
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) => SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0, isUp ? 0.5 : -0.5),
                      end: Offset.zero,
                    ).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Padding(
                    key: ValueKey(tick.price.toStringAsFixed(0)),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(
                          isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                          size: 14,
                          color: isUp ? AppTheme.priceUp : AppTheme.priceDown,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          _previousPrice != null
                              ? '${((tick.price - _previousPrice!).abs()).toStringAsFixed(0)}'
                              : '',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: isUp ? AppTheme.priceUp : AppTheme.priceDown,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Row(
              children: [
                // Multiplier badge
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    key: ValueKey(tick.multiplier.toStringAsFixed(2)),
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: AppTheme.gold.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppTheme.gold.withOpacity(0.3), width: 0.5),
                    ),
                    child: Text(
                      '${_multiplierFormatter.format(tick.multiplier)} demand',
                      style: TextStyle(
                        color: AppTheme.gold,
                        fontSize: 11.sp,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                // Inventory indicator
                _InventoryIndicator(remaining: tick.remainingInventory),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _InventoryIndicator extends StatelessWidget {
  final int remaining;
  const _InventoryIndicator({required this.remaining});

  @override
  Widget build(BuildContext context) {
    final isLow = remaining <= 10;
    final color = isLow ? AppTheme.priceDown : AppTheme.textSecondary;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: Row(
        key: ValueKey(remaining),
        children: [
          if (isLow)
            Padding(
              padding: EdgeInsets.only(right: 4.w),
              child: Icon(Icons.circle, size: 6.r, color: AppTheme.priceDown),
            ),
          Text(
            '$remaining left',
            style: TextStyle(
              color: color,
              fontSize: 11.sp,
              letterSpacing: 1.5,
              fontWeight: isLow ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _PricePlaceholder extends StatelessWidget {
  const _PricePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 220.w,
          height: 42.h,
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: 120.w,
          height: 24.h,
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
      ],
    );
  }
}