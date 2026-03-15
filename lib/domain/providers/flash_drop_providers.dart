import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/price_tick.dart';
import '../../data/repositories/flash_drop_repository.dart';
import '../../core/utils/isolate_parser.dart';

// ── Repository ──────────────────────────────────────────────────────────────

final flashDropRepositoryProvider = Provider<FlashDropRepository>((ref) {
  final repo = FlashDropRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

// ── Product Info ─────────────────────────────────────────────────────────────

final productInfoProvider = Provider<ProductInfo>((ref) {
  return ref.watch(flashDropRepositoryProvider).product;
});

// ── Live Price Stream ─────────────────────────────────────────────────────────

final livePriceProvider = StreamProvider<PriceTick>((ref) {
  final repo = ref.watch(flashDropRepositoryProvider);
  return repo.priceStream;
});

// ── Historical Chart Data (loaded via Isolate) ────────────────────────────────

final chartDataProvider = FutureProvider<ChartData>((ref) async {
  final payload = generateMassiveJsonPayload(50000);
  return parseHistoricalDataInIsolate(payload);
});

// ── Live Chart Points (historical + live appended) ────────────────────────────
// Riverpod 3.x: StateNotifierProvider removed → use NotifierProvider.

final liveChartPointsProvider =
NotifierProvider<LiveChartNotifier, LiveChartState>(LiveChartNotifier.new);

// ── State ─────────────────────────────────────────────────────────────────────

class LiveChartState {
  final List<HistoricalBid> points;
  final double minPrice;
  final double maxPrice;
  final bool isSeeded;

  const LiveChartState({
    this.points = const [],
    this.minPrice = 38000,
    this.maxPrice = 62000,
    this.isSeeded = false,
  });

  LiveChartState copyWith({
    List<HistoricalBid>? points,
    double? minPrice,
    double? maxPrice,
    bool? isSeeded,
  }) {
    return LiveChartState(
      points: points ?? this.points,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      isSeeded: isSeeded ?? this.isSeeded,
    );
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class LiveChartNotifier extends Notifier<LiveChartState> {
  @override
  LiveChartState build() {
    // Seed historical data when the future resolves
    ref.listen<AsyncValue<ChartData>>(
      chartDataProvider,
          (_, next) => next.whenData(seedHistorical),
      fireImmediately: true,
    );

    // Append each live tick
    ref.listen<AsyncValue<PriceTick>>(
      livePriceProvider,
          (_, next) => next.whenData(appendLive),
    );

    return const LiveChartState();
  }

  void seedHistorical(ChartData data) {
    state = LiveChartState(
      points: List.from(data.historical),
      minPrice: data.minPrice,
      maxPrice: data.maxPrice,
      isSeeded: true,
    );
  }

  void appendLive(PriceTick tick) {
    if (!state.isSeeded) return;

    final newPoints = [
      ...state.points,
      HistoricalBid(price: tick.price, timestamp: tick.timestamp),
    ];

    final trimmed = newPoints.length > 350
        ? newPoints.sublist(newPoints.length - 350)
        : newPoints;

    final newMin =
    trimmed.fold(state.minPrice, (m, b) => b.price < m ? b.price : m);
    final newMax =
    trimmed.fold(state.maxPrice, (m, b) => b.price > m ? b.price : m);

    state = state.copyWith(
      points: trimmed,
      minPrice: newMin,
      maxPrice: newMax,
    );
  }
}

// ── Previous Price (for up/down delta) ───────────────────────────────────────
// Riverpod 3.x: StateProvider removed → use a plain Notifier instead.

final previousPriceProvider =
NotifierProvider<PreviousPriceNotifier, double?>(PreviousPriceNotifier.new);

class PreviousPriceNotifier extends Notifier<double?> {
  @override
  double? build() => null;

  void set(double price) => state = price;
}