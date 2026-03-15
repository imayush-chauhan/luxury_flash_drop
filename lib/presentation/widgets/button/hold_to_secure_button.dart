import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';

enum _BuyButtonState { idle, holding, verifying, success, failed }

class HoldToSecureButton extends StatefulWidget {
  final VoidCallback? onSuccess;
  const HoldToSecureButton({super.key, this.onSuccess});

  @override
  State<HoldToSecureButton> createState() => _HoldToSecureButtonState();
}

class _HoldToSecureButtonState extends State<HoldToSecureButton>
    with TickerProviderStateMixin {
  _BuyButtonState _btnState = _BuyButtonState.idle;

  // Progress ring controller (hold duration = 2 s)
  late final AnimationController _ringCtrl;
  late final Animation<double> _ringAnim;

  // Morphing / scale controller
  late final AnimationController _morphCtrl;
  late final Animation<double> _scaleAnim;

  // Success check controller
  late final AnimationController _checkCtrl;
  late final Animation<double> _checkAnim;

  // Loading rotation
  late final AnimationController _spinCtrl;

  @override
  void initState() {
    super.initState();

    _ringCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _ringAnim = CurvedAnimation(parent: _ringCtrl, curve: Curves.easeInOut);

    _morphCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _morphCtrl, curve: Curves.easeOutBack),
    );

    _checkCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _checkAnim = CurvedAnimation(parent: _checkCtrl, curve: Curves.easeOutCubic);

    _spinCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat();
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _morphCtrl.dispose();
    _checkCtrl.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  void _onPointerDown(_) {
    if (_btnState != _BuyButtonState.idle) return;
    setState(() => _btnState = _BuyButtonState.holding);
    _morphCtrl.forward();
    _ringCtrl.forward().then((_) {
      if (_btnState == _BuyButtonState.holding) {
        _onHoldComplete();
      }
    });
  }

  void _onPointerUp(_) {
    if (_btnState == _BuyButtonState.holding) {
      _ringCtrl.reverse();
      _morphCtrl.reverse();
      setState(() => _btnState = _BuyButtonState.idle);
    }
  }

  Future<void> _onHoldComplete() async {
    setState(() => _btnState = _BuyButtonState.verifying);
    _morphCtrl.reverse();

    // Simulate inventory verification
    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted) return;
    setState(() => _btnState = _BuyButtonState.success);
    _checkCtrl.forward();
    widget.onSuccess?.call();

    // Reset after 3 seconds
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    _resetButton();
  }

  void _resetButton() {
    _ringCtrl.reset();
    _morphCtrl.reset();
    _checkCtrl.reset();
    setState(() => _btnState = _BuyButtonState.idle);
  }

  @override
  Widget build(BuildContext context) {
    final isIdle = _btnState == _BuyButtonState.idle;
    final isHolding = _btnState == _BuyButtonState.holding;
    final isVerifying = _btnState == _BuyButtonState.verifying;
    final isSuccess = _btnState == _BuyButtonState.success;

    return Listener(
      onPointerDown: _onPointerDown,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerUp,
      child: AnimatedBuilder(
        animation: Listenable.merge([_ringAnim, _scaleAnim, _checkAnim, _spinCtrl]),
        builder: (context, _) {
          return Transform.scale(
            scale: _scaleAnim.value,
            child: SizedBox(
              height: 64,
              child: CustomPaint(
                painter: _ButtonRingPainter(
                  progress: _ringAnim.value,
                  isActive: isHolding,
                  isSuccess: isSuccess,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32.r),
                    gradient: isSuccess
                        ? const LinearGradient(
                      colors: [Color(0xFF27AE60), Color(0xFF2ECC71)],
                    )
                        : isHolding
                        ? const LinearGradient(
                      colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                    )
                        : const LinearGradient(
                      colors: [AppTheme.gold, AppTheme.goldDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: isSuccess
                        ? [
                      BoxShadow(
                        color: AppTheme.priceUp.withOpacity(0.35),
                        blurRadius: 24.r,
                        spreadRadius: 2,
                      ),
                    ]
                        : isHolding
                        ? [
                      BoxShadow(
                        color: AppTheme.gold.withOpacity(0.2),
                        blurRadius: 16.r,
                      ),
                    ]
                        : [
                      BoxShadow(
                        color: AppTheme.gold.withOpacity(0.4),
                        blurRadius: 20.r,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _ButtonContent(
                    state: _btnState,
                    spinValue: _spinCtrl.value,
                    checkValue: _checkAnim.value,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  final _BuyButtonState state;
  final double spinValue;
  final double checkValue;

  const _ButtonContent({
    required this.state,
    required this.spinValue,
    required this.checkValue,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: switch (state) {
          _BuyButtonState.idle => const _IdleLabel(),
          _BuyButtonState.holding => const _HoldingLabel(),
          _BuyButtonState.verifying => _VerifyingSpinner(value: spinValue),
          _BuyButtonState.success => _SuccessCheck(value: checkValue),
          _BuyButtonState.failed => const _IdleLabel(),
        },
      ),
    );
  }
}

class _IdleLabel extends StatelessWidget {
  const _IdleLabel();
  @override
  Widget build(BuildContext context) {
    return Row(
      key: const ValueKey('idle'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.lock_outline, size: 16.r, color: AppTheme.background),
        const SizedBox(width: 8),
        Text(
          'HOLD TO SECURE',
          style: TextStyle(
            color: AppTheme.background,
            fontSize: 13.sp,
            letterSpacing: 3,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _HoldingLabel extends StatelessWidget {
  const _HoldingLabel();
  @override
  Widget build(BuildContext context) {
    return Text(
      'HOLD…',
      key: const ValueKey('holding'),
      style: TextStyle(
        color: AppTheme.gold,
        fontSize: 13.sp,
        letterSpacing: 4,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _VerifyingSpinner extends StatelessWidget {
  final double value;
  const _VerifyingSpinner({required this.value});
  @override
  Widget build(BuildContext context) {
    return Row(
      key: const ValueKey('verifying'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: value * 2 * math.pi,
          child: const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.gold),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          'VERIFYING',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12.sp,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }
}

class _SuccessCheck extends StatelessWidget {
  final double value;
  const _SuccessCheck({required this.value});
  @override
  Widget build(BuildContext context) {
    return Row(
      key: const ValueKey('success'),
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(20, 20),
          painter: _CheckPainter(progress: value),
        ),
        SizedBox(width: 8.w),
        Text(
          'SECURED',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13.sp,
            letterSpacing: 3,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double progress;
  const _CheckPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(size.width * 0.1, size.height * 0.5);
    path.lineTo(size.width * 0.4, size.height * 0.8);
    path.lineTo(size.width * 0.9, size.height * 0.2);

    final metrics = path.computeMetrics().first;
    final extracted = metrics.extractPath(0, metrics.length * progress);
    canvas.drawPath(extracted, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}

class _ButtonRingPainter extends CustomPainter {
  final double progress;
  final bool isActive;
  final bool isSuccess;

  const _ButtonRingPainter({
    required this.progress,
    required this.isActive,
    required this.isSuccess,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!isActive && !isSuccess) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) + 4;

    final trackPaint = Paint()
      ..color = AppTheme.gold.withOpacity(0.15)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = isSuccess ? AppTheme.priceUp : AppTheme.gold
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ButtonRingPainter old) =>
      old.progress != progress || old.isActive != isActive || old.isSuccess != isSuccess;
}