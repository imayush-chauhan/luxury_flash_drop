import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luxury_flash_drop/core/theme/app_theme.dart';
import 'package:luxury_flash_drop/main.dart';
import 'package:luxury_flash_drop/presentation/pages/product_detail_page.dart';
import 'package:luxury_flash_drop/presentation/widgets/button/hold_to_secure_button.dart';
import 'package:luxury_flash_drop/presentation/widgets/price/live_ticker_bar.dart';

void main() {
  // ── Helper ──────────────────────────────────────────────────────────────────
  // Wraps any widget with ProviderScope + the app's dark theme so every
  // widget under test has access to Riverpod and correct styling.
  Widget wrap(Widget child) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(body: child),
      ),
    );
  }

  // ── 1. Smoke test: app boots without crashing ──────────────────────────────
  testWidgets('App renders without throwing', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: LuxuryFlashDropApp()),
    );
    // One frame to let the widget tree settle (streams/futures still pending).
    await tester.pump();

    // The root MaterialApp must be present.
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  // ── 2. ProductDetailPage contains the app-bar brand name ──────────────────
  testWidgets('ProductDetailPage shows VAULT brand label', (tester) async {
    await tester.pumpWidget(wrap(const ProductDetailPage()));
    await tester.pump();

    // The custom app bar renders the brand word "VAULT".
    expect(find.text('VAULT'), findsWidgets);
  });

  // ── 3. LiveTickerBar renders the LIVE label ────────────────────────────────
  testWidgets('LiveTickerBar shows LIVE label', (tester) async {
    await tester.pumpWidget(wrap(const LiveTickerBar()));
    await tester.pump();

    expect(find.text('LIVE'), findsOneWidget);
  });

  // ── 4. HoldToSecureButton renders idle label ───────────────────────────────
  testWidgets('HoldToSecureButton shows HOLD TO SECURE in idle state',
          (tester) async {
        await tester.pumpWidget(wrap(const HoldToSecureButton()));
        await tester.pump();

        expect(find.text('HOLD TO SECURE'), findsOneWidget);
      });

  // ── 5. HoldToSecureButton changes label while pressed ─────────────────────
  testWidgets('HoldToSecureButton shows HOLD... text while pressed',
          (tester) async {
        await tester.pumpWidget(wrap(const HoldToSecureButton()));
        await tester.pump();

        // Simulate finger-down without releasing.
        final gesture = await tester.startGesture(tester.getCenter(
          find.byType(HoldToSecureButton),
        ));

        // Pump one frame so the state update propagates.
        await tester.pump();

        expect(find.text('HOLD…'), findsOneWidget);

        // Clean up the gesture so the test does not leak.
        await gesture.up();
        await tester.pump();
      });

  // ── 6. HoldToSecureButton snaps back to idle on early release ─────────────
  testWidgets('HoldToSecureButton returns to idle state after early release',
          (tester) async {
        await tester.pumpWidget(wrap(const HoldToSecureButton()));
        await tester.pump();

        final gesture = await tester.startGesture(tester.getCenter(
          find.byType(HoldToSecureButton),
        ));
        await tester.pump(const Duration(milliseconds: 500)); // hold halfway
        await gesture.up();

        // Let the reverse animation finish.
        await tester.pumpAndSettle();

        expect(find.text('HOLD TO SECURE'), findsOneWidget);
      });

  // ── 7. HoldToSecureButton fires onSuccess after full 2-second hold ────────
  testWidgets('HoldToSecureButton triggers onSuccess after full hold',
          (tester) async {
        bool successFired = false;

        await tester.pumpWidget(
          wrap(HoldToSecureButton(onSuccess: () => successFired = true)),
        );
        await tester.pump();

        final gesture = await tester.startGesture(tester.getCenter(
          find.byType(HoldToSecureButton),
        ));

        // Advance past the 2-second ring fill.
        await tester.pump(const Duration(seconds: 2, milliseconds: 50));

        // Release (hold is already complete — state machine moved on).
        await gesture.up();

        // Let the verification delay (1.8 s) and success animation run.
        await tester.pump(const Duration(seconds: 2));

        expect(successFired, isTrue);
      });

  // ── 8. Theme background color is correct ──────────────────────────────────
  test('AppTheme background color matches design spec', () {
    expect(AppTheme.background, const Color(0xFF0A0A0F));
  });

  // ── 9. AppTheme gold accent color matches design spec ─────────────────────
  test('AppTheme gold color matches design spec', () {
    expect(AppTheme.gold, const Color(0xFFD4AF37));
  });

  // ── 10. ProductDetailPage has a CustomScrollView ──────────────────────────
  testWidgets('ProductDetailPage uses CustomScrollView for content',
          (tester) async {
        await tester.pumpWidget(wrap(const ProductDetailPage()));
        await tester.pump();

        expect(find.byType(CustomScrollView), findsOneWidget);
      });
}