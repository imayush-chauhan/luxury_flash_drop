import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/price_tick.dart';

class ProductHero extends StatelessWidget {
  final ProductInfo product;
  const ProductHero({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Watch hero image (custom painted placeholder)
        Container(
          height: 280.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: AppTheme.border, width: 0.5),
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            children: [
              // Radial gradient background
              Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.8,
                    colors: [Color(0xFF1C1C28), AppTheme.background],
                  ),
                ),
              ),
              // Decorative ring pattern
              Center(
                child: CustomPaint(
                  size: const Size(220, 220),
                  painter: _WatchFacePainter(),
                ),
              ),
              // Brand watermark
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    product.brand,
                    style: const TextStyle(
                      color: AppTheme.gold,
                      fontSize: 11,
                      letterSpacing: 8,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              // Flash drop badge
              Positioned(
                top: 16,
                right: 16,
                child: _FlashDropBadge(),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
        // Brand label
        Text(
          product.brand,
          style: TextStyle(
            color: AppTheme.gold,
            fontSize: 11.sp,
            letterSpacing: 4,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        // Product name
        Text(
          product.name,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 32.sp,
            fontWeight: FontWeight.w300,
            fontFamily: 'Cormorant Garamond',
            letterSpacing: -0.5,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        // Subtitle
        Text(
          product.subtitle,
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13.sp,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 16.h),
        // Description
        Text(
          product.description,
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14.sp,
            height: 1.6,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _FlashDropBadge extends StatefulWidget {
  @override
  State<_FlashDropBadge> createState() => _FlashDropBadgeState();
}

class _FlashDropBadgeState extends State<_FlashDropBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: AppTheme.background.withOpacity(0.85),
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(color: AppTheme.gold.withOpacity(0.4), width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6.w,
              height: 6.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.priceDown.withOpacity(_pulse.value),
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              'FLASH DROP',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 9.sp,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WatchFacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;

    // Outer bezel
    canvas.drawCircle(
      center, r,
      Paint()
        ..color = const Color(0xFF2A2A3A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    // Inner ring
    canvas.drawCircle(
      center, r - 10,
      Paint()
        ..color = const Color(0xFF1A1A2A)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center, r - 10,
      Paint()
        ..color = AppTheme.gold.withOpacity(0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Hour markers
    final markerPaint = Paint()
      ..color = AppTheme.gold.withOpacity(0.7)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 12; i++) {
      final angle = (i / 12) * 2 * math.pi - math.pi / 2;
      final isMain = i % 3 == 0;
      final outerR = r - 16.0;
      final innerR = isMain ? outerR - 14.0 : outerR - 8.0;

      canvas.drawLine(
        Offset(center.dx + innerR * math.cos(angle), center.dy + innerR * math.sin(angle)),
        Offset(center.dx + outerR * math.cos(angle), center.dy + outerR * math.sin(angle)),
        markerPaint..strokeWidth = isMain ? 2.0 : 1.0,
      );
    }

    // Subdials circles
    for (final offset in [
      Offset(center.dx - r * 0.35, center.dy),
      Offset(center.dx + r * 0.35, center.dy),
      Offset(center.dx, center.dy + r * 0.35),
    ]) {
      canvas.drawCircle(offset, r * 0.18,
          Paint()..color = const Color(0xFF0F0F1A)..style = PaintingStyle.fill);
      canvas.drawCircle(offset, r * 0.18,
          Paint()..color = AppTheme.gold.withOpacity(0.2)..style = PaintingStyle.stroke..strokeWidth = 0.8);
    }

    // Center crown
    canvas.drawCircle(center, 4,
        Paint()..color = AppTheme.gold..style = PaintingStyle.fill);
    canvas.drawCircle(center, 6,
        Paint()..color = AppTheme.gold.withOpacity(0.3)..style = PaintingStyle.stroke..strokeWidth = 1);

    // Hands
    _drawHand(canvas, center, 12, r * 0.55, AppTheme.textPrimary, 2.0); // hour
    _drawHand(canvas, center, 33, r * 0.68, AppTheme.textPrimary, 1.5); // minute
    _drawHand(canvas, center, 48, r * 0.72, AppTheme.priceDown, 0.8);   // second
  }

  void _drawHand(Canvas canvas, Offset center, int steps, double length, Color color, double width) {
    final angle = (steps / 60) * 2 * math.pi - math.pi / 2;
    canvas.drawLine(
      center,
      Offset(center.dx + length * math.cos(angle), center.dy + length * math.sin(angle)),
      Paint()..color = color..strokeWidth = width..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class ProductSpecsRow extends StatelessWidget {
  final ProductInfo product;
  const ProductSpecsRow({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SPECIFICATIONS',
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 9.sp,
              letterSpacing: 3,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 16.h),
          ...product.specs.map((spec) {
            final parts = spec.split(': ');
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                children: [
                  Text(
                    parts[0].toUpperCase(),
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 10.sp,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    parts.length > 1 ? parts[1] : '',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}