import 'dart:async';
import 'dart:math';

import '../models/trading_models.dart';

class MarketFeed {
  MarketFeed({
    required Map<String, int> initialPrices,
    this.ticksPerSecondPerStock = 1,
  }) : prices = Map<String, int>.from(initialPrices);

  final Map<String, int> prices;
  final Random _random = Random();
  Timer? _timer;
  int ticksPerSecondPerStock;

  void start(void Function(String symbol, int newPricePaise) onTick) {
    stop();
    _schedule(onTick);
  }

  void configureRate(int ticksPerSecond, void Function(String, int) onTick) {
    ticksPerSecondPerStock = ticksPerSecond.clamp(1, 10).toInt();
    if (_timer != null) {
      _schedule(onTick);
    }
  }

  void _schedule(void Function(String, int) onTick) {
    _timer?.cancel();
    // One symbol is updated per event. At 5 ticks/second/stock, the
    // aggregate feed emits 50 ticks/second across the 10 instruments.
    final intervalMs = max(1, (1000 / (availableStocks.length * ticksPerSecondPerStock)).round()).toInt();
    _timer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      final stock = availableStocks[_random.nextInt(availableStocks.length)];
      final current = prices[stock.symbol] ?? stock.initialPricePaise;
      final movementPercent = (_random.nextInt(101) - 50); // -0.50% to +0.50%
      var delta = (current * movementPercent / 10000).round();
      if (delta == 0) delta = _random.nextBool() ? 1 : -1;
      final next = max(1, current + delta).toInt();
      prices[stock.symbol] = next;
      onTick(stock.symbol, next);
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() => stop();
}
