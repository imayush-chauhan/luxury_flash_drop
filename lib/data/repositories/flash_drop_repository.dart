import 'dart:async';
import 'dart:math';
import '../models/price_tick.dart';

class FlashDropRepository {
  static final FlashDropRepository _instance = FlashDropRepository._internal();
  factory FlashDropRepository() => _instance;
  FlashDropRepository._internal();

  final Random _rand = Random();
  StreamController<PriceTick>? _controller;

  // Product info
  final ProductInfo product = const ProductInfo(
    id: 'rolex-daytona-2025',
    name: 'Cosmograph Daytona',
    brand: 'ROLEX',
    subtitle: 'Platinum — Limited Flash Drop',
    description:
    'Ref. 116506 — ice-blue dial, meteorite sub-dials, platinum oyster bracelet. '
        'One of 47 pieces released globally in this flash event.',
    basePrice: 45000.0,
    totalInventory: 47,
    specs: [
      'Movement: Cal. 4130 Automatic',
      'Case: 40mm Platinum',
      'Dial: Ice Blue',
      'Water Resistance: 100m',
      'Power Reserve: 72 Hours',
    ],
  );

  double _currentPrice = 45000.0;
  int _remainingInventory = 47;
  double _multiplier = 1.0;

  Stream<PriceTick> get priceStream {
    _controller?.close();
    _controller = StreamController<PriceTick>.broadcast();
    _startEmitting();
    return _controller!.stream;
  }

  void _startEmitting() {
    Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (_controller == null || _controller!.isClosed) {
        timer.cancel();
        return;
      }

      // Simulate demand-driven price fluctuation
      final demandFactor = (47 - _remainingInventory) / 47;
      final volatility = 150.0 + (demandFactor * 300);
      _currentPrice += (_rand.nextDouble() - 0.45) * volatility;

      // Clamp price
      _currentPrice = _currentPrice.clamp(38000.0, 62000.0);

      // Occasionally reduce inventory
      if (_rand.nextDouble() < 0.04 && _remainingInventory > 1) {
        _remainingInventory--;
      }

      _multiplier = _currentPrice / product.basePrice;

      _controller!.add(
        PriceTick(
          price: _currentPrice,
          remainingInventory: _remainingInventory,
          timestamp: DateTime.now(),
          multiplier: _multiplier,
        ),
      );
    });
  }

  PriceTick get initialTick => PriceTick(
    price: _currentPrice,
    remainingInventory: _remainingInventory,
    timestamp: DateTime.now(),
    multiplier: _multiplier,
  );

  void dispose() {
    _controller?.close();
    _controller = null;
  }
}