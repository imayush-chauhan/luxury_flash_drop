import 'dart:math';

class PriceTick {
  final double price;
  final int remainingInventory;
  final DateTime timestamp;
  final double multiplier;

  const PriceTick({
    required this.price,
    required this.remainingInventory,
    required this.timestamp,
    required this.multiplier,
  });
}

class ProductInfo {
  final String id;
  final String name;
  final String brand;
  final String subtitle;
  final String description;
  final double basePrice;
  final int totalInventory;
  final List<String> specs;

  const ProductInfo({
    required this.id,
    required this.name,
    required this.brand,
    required this.subtitle,
    required this.description,
    required this.basePrice,
    required this.totalInventory,
    required this.specs,
  });
}

class HistoricalBid {
  final double price;
  final DateTime timestamp;

  const HistoricalBid({required this.price, required this.timestamp});

  factory HistoricalBid.fromJson(Map<String, dynamic> json) {
    return HistoricalBid(
      price: (json['price'] as num).toDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['ts'] as int),
    );
  }
}

class ChartData {
  final List<HistoricalBid> historical;
  final double minPrice;
  final double maxPrice;

  const ChartData({
    required this.historical,
    required this.minPrice,
    required this.maxPrice,
  });
}

/// Generates a massive dummy JSON payload for the isolate stress test
String generateMassiveJsonPayload(int count) {
  final rand = Random(42);
  final sb = StringBuffer('[');
  const basePrice = 45000.0;
  var currentPrice = basePrice;
  final now = DateTime.now().millisecondsSinceEpoch;

  for (int i = 0; i < count; i++) {
    currentPrice += (rand.nextDouble() - 0.48) * 200;
    if (currentPrice < 38000) currentPrice = 38000;
    if (currentPrice > 55000) currentPrice = 55000;

    if (i > 0) sb.write(',');
    sb.write(
      '{"id":$i,"price":${currentPrice.toStringAsFixed(2)},"ts":${now - (count - i) * 60000},'
          '"bidder":"user_${rand.nextInt(9999)}","session":"${rand.nextInt(100000)}",'
          '"meta":{"device":"mobile","region":"IN","valid":true}}',
    );
  }
  sb.write(']');
  return sb.toString();
}