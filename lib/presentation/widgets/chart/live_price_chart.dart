import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/providers/flash_drop_providers.dart';
import 'price_chart_painter.dart';

class LivePriceChart extends ConsumerWidget {
  const LivePriceChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chartAsync = ref.watch(chartDataProvider);
    final liveState = ref.watch(liveChartPointsProvider);

    return Container(
      height: 200.h,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      clipBehavior: Clip.hardEdge,
      child: chartAsync.when(
        loading: () => const _ChartSkeleton(),
        error: (e, _) => Center(
          child: Text('Chart unavailable', style: TextStyle(color: AppTheme.textMuted)),
        ),
        data: (_) {
          if (!liveState.isSeeded) return const _ChartSkeleton();
          return Stack(
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  painter: PriceChartPainter(
                    points: liveState.points,
                    minPrice: liveState.minPrice,
                    maxPrice: liveState.maxPrice,
                  ),
                  size: Size.infinite,
                ),
              ),
              // Chart label
              Positioned(
                top: 12.h,
                left: 16.w,
                child: Text(
                  'LIVE DEMAND CURVE',
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 9.sp,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              // Data point count
              Positioned(
                top: 12.h,
                right: 16.w,
                child: Text(
                  '${liveState.points.length} pts',
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 9.sp,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChartSkeleton extends StatefulWidget {
  const _ChartSkeleton();
  @override
  State<_ChartSkeleton> createState() => _ChartSkeletonState();
}

class _ChartSkeletonState extends State<_ChartSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _shimmer = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (context, _) => Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 20.w,
                  height: 20.h,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.gold.withOpacity(_shimmer.value),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Parsing 50,000 bids…',
                  style: TextStyle(
                    color: AppTheme.textMuted.withOpacity(_shimmer.value),
                    fontSize: 10.sp,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}