import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app_021/state/trading_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TradingStore order validation', () {
    late TradingStore store;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      store = TradingStore();
      // initialize() is intentionally not needed for pure order tests:
      // the constructor seeds the in-memory market prices.
    });


    test('rejects zero quantity', () {
      final result = store.placeOrder(symbol: 'TCS', side: 'BUY', quantity: 0);
      expect(result.success, isFalse);
      expect(result.message, contains('positive'));
    });

    test('rejects unknown stock', () {
      final result = store.placeOrder(symbol: 'UNKNOWN', side: 'BUY', quantity: 1);
      expect(result.success, isFalse);
    });

    test('buy deducts wallet and creates holding', () {
      final before = store.walletBalancePaise;
      final result = store.placeOrder(symbol: 'TCS', side: 'BUY', quantity: 2);
      expect(result.success, isTrue);
      expect(store.holdings['TCS']!.quantity, 2);
      expect(store.walletBalancePaise, before - store.priceOf('TCS') * 2);
    });

    test('sell cannot exceed holding quantity', () {
      final result = store.placeOrder(symbol: 'TCS', side: 'SELL', quantity: 1);
      expect(result.success, isFalse);
      expect(result.message, contains('enough shares'));
    });
  });
}
