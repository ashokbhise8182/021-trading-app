import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/trading_store.dart';
import 'watchlists_screen.dart';
import 'market_screen.dart';
import 'holdings_screen.dart';
import 'orders_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  final pages = const [WatchlistsScreen(), MarketScreen(), HoldingsScreen(), OrdersScreen()];
  final titles = const ['Watchlists', 'Live Market', 'Holdings', 'Orders'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[index], style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Selector<TradingStore, int>(
                selector: (_, store) => store.walletBalancePaise,
                builder: (_, balance, __) => Text('₹${(balance / 100).toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF8FDFB1))),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.star_border), selectedIcon: Icon(Icons.star), label: 'Watchlist'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Market'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Holdings'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Orders'),
        ],
      ),
    );
  }
}
