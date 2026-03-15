import 'dart:convert';
import 'dart:isolate';

import '../../data/models/price_tick.dart';

/// Runs in a separate isolate — parses the massive JSON payload
/// and returns a ChartData object, never touching the UI thread.
ChartData _parseInIsolate(String jsonPayload) {
  final List<dynamic> raw = jsonDecode(jsonPayload) as List<dynamic>;
  final bids = <HistoricalBid>[];

  for (final item in raw) {
    bids.add(HistoricalBid.fromJson(item as Map<String, dynamic>));
  }

  // Downsample to max 300 points for the chart (LTTB-lite: take every nth)
  final List<HistoricalBid> sampled;
  if (bids.length > 300) {
    final step = bids.length ~/ 300;
    sampled = [
      for (int i = 0; i < bids.length; i += step) bids[i],
    ];
  } else {
    sampled = bids;
  }

  double minP = double.infinity;
  double maxP = double.negativeInfinity;
  for (final b in sampled) {
    if (b.price < minP) minP = b.price;
    if (b.price > maxP) maxP = b.price;
  }

  return ChartData(
    historical: sampled,
    minPrice: minP,
    maxPrice: maxP,
  );
}

/// Public API — offloads heavy parse to an isolate, returns on completion.
Future<ChartData> parseHistoricalDataInIsolate(String jsonPayload) async {
  return await Isolate.run(() => _parseInIsolate(jsonPayload));
}