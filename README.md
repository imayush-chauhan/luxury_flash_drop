# VAULT — Luxury Flash Drop

A production-grade Flutter Product Detail Page for ultra-luxury flash sale items with real-time pricing, custom charts, and a premium buy-flow animation.

## Features

- **Live Price Stream** — Mock WebSocket (800ms) with animated price ticking up/down
- **Isolate-parsed Chart** — 50,000 historical bids parsed off the UI thread via `Isolate.run`
- **Custom Line Chart** — `CustomPainter` with cubic bezier smoothing, gradient fill, live data appending
- **Hold-to-Secure Button** — Full state machine: idle → hold → verify → success
- **Luxury Dark UI** — Cormorant Garamond typography, gold palette, custom watch face painter

## Getting Started

```bash
flutter pub get
flutter run
```

Requires Flutter 3.10+ and Dart 3.0+.

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for a detailed breakdown of state management, isolate communication, and folder structure.