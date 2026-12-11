
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app_021/state/trading_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('TradingStore initializes and disposes', () async {
    SharedPreferences.setMockInitialValues({});

    final store = TradingStore();
    await store.initialize();

    expect(store.ready, isTrue);

    store.dispose();
  });
}
