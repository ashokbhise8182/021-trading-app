
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trading_models.dart';
import '../services/market_feed.dart';

class TradingStore extends ChangeNotifier {
  static const _watchlistsKey = 'watchlists_v1';
  static const _walletKey = 'wallet_paise_v1';
  static const _holdingsKey = 'holdings_v1';
  static const _ordersKey = 'orders_v1';

  late final MarketFeed marketFeed;

  final Map<String, int> _prices = {
    for (final stock in availableStocks)
      stock.symbol: stock.initialPricePaise,
  };

  final Map<String, int> _previousPrices = {};
  final Map<String, int> _priceVersion = {};

  List<Watchlist> watchlists = [];
  Map<String, Holding> holdings = {};
  List<TradeOrder> orders = [];

  int walletBalancePaise = 100000000;
  int ticksPerSecondPerStock = 1;
  bool ready = false;

  Map<String, int> get prices => Map.unmodifiable(_prices);

  int priceOf(String symbol) => _prices[symbol] ?? 0;

  int previousPriceOf(String symbol) =>
      _previousPrices[symbol] ?? priceOf(symbol);

  int priceVersionOf(String symbol) =>
      _priceVersion[symbol] ?? 0;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    final watchlistRaw = prefs.getString(_watchlistsKey);

    if (watchlistRaw != null) {
      try {
        watchlists = (jsonDecode(watchlistRaw) as List)
            .map((e) => Watchlist.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList();
      } catch (_) {
        watchlists = [];
      }
    }

    if (watchlists.isEmpty) {
      watchlists = [
        Watchlist(
          id: 'default',
          name: 'My Watchlist',
          symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'],
        ),
      ];
    }

    walletBalancePaise =
        prefs.getInt(_walletKey) ?? walletBalancePaise;

    final holdingsRaw = prefs.getString(_holdingsKey);

    if (holdingsRaw != null) {
      try {
        for (final item in jsonDecode(holdingsRaw) as List) {
          final holding = Holding.fromJson(
            Map<String, dynamic>.from(item as Map),
          );

          if (holding.quantity > 0) {
            holdings[holding.symbol] = holding;
          }
        }
      } catch (_) {}
    }

    final ordersRaw = prefs.getString(_ordersKey);

    if (ordersRaw != null) {
      try {
        orders = (jsonDecode(ordersRaw) as List)
            .map((e) => TradeOrder.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList();
      } catch (_) {
        orders = [];
      }
    }

    marketFeed = MarketFeed(initialPrices: _prices);

    ready = true;
    marketFeed.start(_onPriceTick);

    notifyListeners();
  }

  void _onPriceTick(String symbol, int newPricePaise) {
    _previousPrices[symbol] =
        _prices[symbol] ?? newPricePaise;

    _prices[symbol] = newPricePaise;

    _priceVersion[symbol] =
        (_priceVersion[symbol] ?? 0) + 1;

    notifyListeners();
  }

  void setTickRate(int value) {
    ticksPerSecondPerStock = value.clamp(1, 10).toInt();

    marketFeed.configureRate(
      ticksPerSecondPerStock,
      _onPriceTick,
    );

    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _watchlistsKey,
      jsonEncode(watchlists.map((e) => e.toJson()).toList()),
    );

    await prefs.setInt(_walletKey, walletBalancePaise);

    await prefs.setString(
      _holdingsKey,
      jsonEncode(holdings.values.map((e) => e.toJson()).toList()),
    );

    await prefs.setString(
      _ordersKey,
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> createWatchlist(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return;

    watchlists = [
      ...watchlists,
      Watchlist(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: clean,
        symbols: [],
      ),
    ];

    await _persist();
    notifyListeners();
  }

  Future<void> renameWatchlist(String id, String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return;

    final list = watchlists.firstWhere((e) => e.id == id);
    list.name = clean;

    watchlists = [...watchlists];

    await _persist();
    notifyListeners();
  }

  Future<void> deleteWatchlist(String id) async {
    if (watchlists.length <= 1) return;

    watchlists = watchlists.where((e) => e.id != id).toList();

    await _persist();
    notifyListeners();
  }

  Future<void> addStock(String listId, String symbol) async {
    final list = watchlists.firstWhere((e) => e.id == listId);

    if (!list.symbols.contains(symbol)) {
      list.symbols.add(symbol);
      watchlists = [...watchlists];

      await _persist();
      notifyListeners();
    }
  }

  Future<void> removeStock(String listId, String symbol) async {
    final list = watchlists.firstWhere((e) => e.id == listId);

    list.symbols.remove(symbol);
    watchlists = [...watchlists];

    await _persist();
    notifyListeners();
  }

  Future<void> reorderStock(
    String listId,
    int oldIndex,
    int newIndex,
  ) async {
    final list = watchlists.firstWhere((e) => e.id == listId);

    if (newIndex > oldIndex) newIndex -= 1;

    final item = list.symbols.removeAt(oldIndex);
    list.symbols.insert(newIndex, item);

    watchlists = [...watchlists];

    await _persist();
    notifyListeners();
  }

  OrderResult placeOrder({
    required String symbol,
    required String side,
    required int quantity,
  }) {
    if (quantity <= 0) {
      return const OrderResult(
        success: false,
        message: 'Quantity must be a positive whole number.',
      );
    }

    if (!_prices.containsKey(symbol)) {
      return const OrderResult(
        success: false,
        message: 'Please select a valid stock.',
      );
    }

    final executionPrice = priceOf(symbol);
    final total = executionPrice * quantity;

    if (side == 'BUY') {
      if (total > walletBalancePaise) {
        return const OrderResult(
          success: false,
          message: 'Insufficient wallet balance for this order.',
        );
      }

      walletBalancePaise -= total;

      final existing = holdings[symbol];

      if (existing == null) {
        holdings[symbol] = Holding(
          symbol: symbol,
          quantity: quantity,
          averagePricePaise: executionPrice,
        );
      } else {
        final oldCost =
            existing.averagePricePaise * existing.quantity;

        existing.quantity += quantity;

        existing.averagePricePaise =
            ((oldCost + total) / existing.quantity).round();
      }
    } else if (side == 'SELL') {
      final existing = holdings[symbol];

      if (existing == null || existing.quantity < quantity) {
        return const OrderResult(
          success: false,
          message: 'You do not hold enough shares to sell this quantity.',
        );
      }

      existing.quantity -= quantity;
      walletBalancePaise += total;

      if (existing.quantity == 0) {
        holdings.remove(symbol);
      }
    } else {
      return const OrderResult(
        success: false,
        message: 'Select Buy or Sell.',
      );
    }

    final order = TradeOrder(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPricePaise: executionPrice,
      totalPaise: total,
      createdAt: DateTime.now(),
    );

    // Create a new list so Provider detects the change.
    orders = [order, ...orders];

    // Save order history and account data.
    _persist().catchError((error) {
      debugPrint('Order persistence failed: $error');
    });

    notifyListeners();

    return OrderResult(
      success: true,
      message: '$side order executed successfully.',
      order: order,
    );
  }

  @override
  void dispose() {
    if (ready) {
      marketFeed.dispose();
    }

    super.dispose();
  }
}
