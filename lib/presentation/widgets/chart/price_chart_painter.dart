import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/price_tick.dart';

class PriceChartPainter extends CustomPainter {
  final List<HistoricalBid> points;
  final double minPrice;
  final double maxPrice;
  final double? currentPrice;

  PriceChartPainter({
    required this.points,
    required this.minPrice,
    required this.maxPrice,
    this.currentPrice,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final padding = EdgeInsets.only(left: 8.w, right: 8.r, top: 16.h, bottom: 24.h);
    final chartW = size.width - padding.left - padding.right;
    final chartH = size.height - padding.top - padding.bottom;

    final priceRange = (maxPrice - minPrice).clamp(1.0, double.infinity);

    // Helper: map a bid to an Offset
    Offset toOffset(int index, HistoricalBid bid) {
      final x = padding.left + (index / (points.length - 1).clamp(1, double.infinity)) * chartW;
      final y = padding.top + (1 - (bid.price - minPrice) / priceRange) * chartH;
      return Offset(x, y);
    }

    // ── Build path ────────────────────────────────────────────────────────────
    final linePath = Path();
    final fillPath = Path();

    for (int i = 0; i < points.length; i++) {
      final offset = toOffset(i, points[i]);
      if (i == 0) {
        linePath.moveTo(offset.dx, offset.dy);
        fillPath.moveTo(offset.dx, size.height - padding.bottom);
        fillPath.lineTo(offset.dx, offset.dy);
      } else {
        // Smooth cubic bezier
        final prev = toOffset(i - 1, points[i - 1]);
        final cp1 = Offset(prev.dx + (offset.dx - prev.dx) * 0.5, prev.dy);
        final cp2 = Offset(prev.dx + (offset.dx - prev.dx) * 0.5, offset.dy);
        linePath.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, offset.dx, offset.dy);
        fillPath.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, offset.dx, offset.dy);
      }
    }

    // Close fill path
    final lastOffset = toOffset(points.length - 1, points.last);
    fillPath.lineTo(lastOffset.dx, size.height - padding.bottom);
    fillPath.close();

    // ── Draw grid lines ───────────────────────────────────────────────────────
    final gridPaint = Paint()
      ..color = AppTheme.border.withOpacity(0.5)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const gridLines = 4;
    for (int i = 0; i <= gridLines; i++) {
      final y = padding.top + (i / gridLines) * chartH;
      canvas.drawLine(Offset(padding.left, y), Offset(size.width - padding.right, y), gridPaint);

      // Price label
      final price = maxPrice - (i / gridLines) * priceRange;
      _drawPriceLabel(canvas, price, Offset(padding.left + 4, y - 10));
    }

    // ── Draw fill gradient ────────────────────────────────────────────────────
    final fillShader = ui.Gradient.linear(
      Offset(0, padding.top),
      Offset(0, size.height - padding.bottom),
      [AppTheme.chartFill.withOpacity(0.4), AppTheme.chartFill.withOpacity(0.0)],
    );
    final fillPaint = Paint()
      ..shader = fillShader
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    // ── Draw line ─────────────────────────────────────────────────────────────
    final linePaint = Paint()
      ..color = AppTheme.chartLine
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, linePaint);

    // ── Current price dot ─────────────────────────────────────────────────────
    if (points.isNotEmpty) {
      final dotOffset = toOffset(points.length - 1, points.last);

      // Outer glow
      canvas.drawCircle(
        dotOffset,
        6,
        Paint()..color = AppTheme.gold.withOpacity(0.25),
      );
      // Middle ring
      canvas.drawCircle(
        dotOffset,
        4,
        Paint()..color = AppTheme.gold.withOpacity(0.5),
      );
      // Core dot
      canvas.drawCircle(
        dotOffset,
        2.5,
        Paint()..color = AppTheme.gold,
      );
    }
  }

  void _drawPriceLabel(Canvas canvas, double price, Offset position) {
    final label = '\$${(price / 1000).toStringAsFixed(0)}k';
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: AppTheme.textMuted,
          fontSize: 9.sp,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, position);
  }

  @override
  bool shouldRepaint(PriceChartPainter old) {
    return old.points != points || old.currentPrice != currentPrice;
  }
}