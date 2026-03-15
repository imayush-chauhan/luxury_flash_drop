# Architecture — Luxury Flash Drop PDP

## State Management: Riverpod

Riverpod was chosen over BLoC for three reasons:
1. **Compile-time safety** — providers are globally scoped and type-checked, eliminating `context.read<X>()` boilerplate.
2. **Composability** — providers can watch other providers declaratively (e.g. `liveChartPointsProvider` reacts to both `chartDataProvider` and `livePriceProvider` automatically).
3. **Lifecycle management** — `ref.onDispose` handles stream cleanup without a dedicated `close()` call in widget code.

---

## Folder Structure

```
lib/
├── core/
│   ├── theme/
│   │   └── app_theme.dart          # Colors, typography, ThemeData
│   └── utils/
│       └── isolate_parser.dart     # Dart Isolate entry point for JSON parsing
│
├── data/
│   ├── models/
│   │   └── price_tick.dart         # PriceTick, HistoricalBid, ChartData, ProductInfo
│   └── repositories/
│       └── flash_drop_repository.dart  # Mock WebSocket (Timer-based stream)
│
├── domain/
│   └── providers/
│       └── flash_drop_providers.dart   # All Riverpod providers + state notifiers
│
├── presentation/
│   ├── pages/
│   │   └── product_detail_page.dart   # Root page, app bar, sticky buy bar
│   └── widgets/
│       ├── chart/
│       │   ├── price_chart_painter.dart   # CustomPainter for line chart
│       │   └── live_price_chart.dart      # Widget wrapper + skeleton loader
│       ├── price/
│       │   ├── live_price_display.dart    # TweenAnimationBuilder price ticker
│       │   └── live_ticker_bar.dart       # Top scrolling live bar
│       ├── button/
│       │   └── hold_to_secure_button.dart # Full state-machine buy button
│       │── product_hero.dart              # Watch face CustomPainter + specs
│       │── app_bar.dart
│       │── auth_badge.dart
│       │── section_divider.dart
│       └── sticky_buy_bar.dart
│
└── main.dart
```

---

## Layer Responsibilities

| Layer | Responsibility |
|-------|----------------|
| `data/` | Raw data access: model definitions, mock repository emitting `Stream<PriceTick>` |
| `domain/` | Business logic: Riverpod providers, `LiveChartNotifier` (StateNotifier) |
| `presentation/` | Pure UI: consumes providers, no business logic |

---

## Isolate Communication

**Problem**: Parsing 50,000 JSON objects on the main thread would jank the loading spinner.

**Solution**: `Isolate.run()` (Dart 2.19+) — the simplest isolate API.

```dart
// isolate_parser.dart
Future<ChartData> parseHistoricalDataInIsolate(String jsonPayload) async {
  return await Isolate.run(() => _parseInIsolate(jsonPayload));  // runs in new isolate
}
```

`_parseInIsolate` is a top-level function (required — closures can't cross isolate boundaries). It:
1. `jsonDecode`s the 50k-item list
2. Downsamples to ≤300 points (every nth item) for chart rendering
3. Computes `min/max` price for the Y-axis
4. Returns a `ChartData` record back to the main isolate

The `chartDataProvider` (FutureProvider) awaits this, then `liveChartPointsProvider` seeds itself via `ref.listen`. The UI shows a shimmer skeleton until the future resolves — **zero frame drops**.

---

## Live Price Stream

`FlashDropRepository` uses a `Timer.periodic(800ms)` to simulate a WebSocket. It emits `PriceTick` (price, inventory, multiplier, timestamp) via a `StreamController.broadcast()`.

`livePriceProvider` (StreamProvider) wraps this stream. `LiveChartNotifier` listens and appends each tick to the chart points list, trimming to 350 points max.

---

## Buy Button State Machine

```
idle ──(hold down)──► holding ──(2s complete)──► verifying ──(~1.8s)──► success
         │
    (release early)
         │
         ▼
        idle
```

Three `AnimationController`s handle:
- `_ringCtrl`: Progress ring fill (2 seconds, reversed on early release)
- `_morphCtrl`: Button scale press-down effect
- `_checkCtrl`: Animated checkmark draw on success

All controllers are driven by `AnimatedBuilder` wrapping a single `CustomPaint` ring + `AnimatedContainer` body.

---

## Performance Notes

- `RepaintBoundary` wraps the `CustomPaint` chart to isolate repaints
- `PriceChartPainter.shouldRepaint` returns false when data hasn't changed
- Chart downsamples to 300 points maximum (LTTB-lite)
- `AnimatedSwitcher` and `TweenAnimationBuilder` use the widget tree's built-in rasterization cache
- `BouncingScrollPhysics` on `CustomScrollView` for 60fps scroll feel