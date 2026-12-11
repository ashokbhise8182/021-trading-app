import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/trading_store.dart';
import 'common.dart';

enum HoldingSort { pnl, symbol, value }

class HoldingsScreen extends StatefulWidget {
  const HoldingsScreen({super.key});
  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends State<HoldingsScreen> {
  HoldingSort sort = HoldingSort.pnl;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TradingStore>();
    final rows = store.holdings.values.toList();
    rows.sort((a, b) {
      switch (sort) {
        case HoldingSort.symbol: return a.symbol.compareTo(b.symbol);
        case HoldingSort.value: return (b.quantity * store.priceOf(b.symbol)).compareTo(a.quantity * store.priceOf(a.symbol));
        case HoldingSort.pnl:
          final ap = (store.priceOf(a.symbol) - a.averagePricePaise) * a.quantity;
          final bp = (store.priceOf(b.symbol) - b.averagePricePaise) * b.quantity;
          return bp.compareTo(ap);
      }
    });
    final invested = rows.fold<int>(0, (sum, h) => sum + h.averagePricePaise * h.quantity);
    final current = rows.fold<int>(0, (sum, h) => sum + store.priceOf(h.symbol) * h.quantity);
    final pnl = current - invested;
    final pnlPct = invested == 0 ? 0.0 : pnl * 100 / invested;

    return Column(children: [
      Card(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 8),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Portfolio summary', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(children: [
              _metric('Invested', money(invested)),
              _metric('Current value', money(current)),
              _metric('Total P&L', '${signedMoney(pnl)}\n${signedPercent(pnlPct)}', color: pnl >= 0 ? const Color(0xFF42C98A) : const Color(0xFFFF6474)),
            ]),
          ]),
        ),
      ),
      SectionTitle('Your holdings', trailing: DropdownButton<HoldingSort>(
        value: sort,
        underline: const SizedBox.shrink(),
        items: const [
          DropdownMenuItem(value: HoldingSort.pnl, child: Text('P&L')),
          DropdownMenuItem(value: HoldingSort.symbol, child: Text('Symbol')),
          DropdownMenuItem(value: HoldingSort.value, child: Text('Value')),
        ],
        onChanged: (value) => setState(() => sort = value ?? HoldingSort.pnl),
      )),
      Expanded(
        child: rows.isEmpty
            ? const Center(child: Text('No holdings yet. Place a Buy order to build your portfolio.'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                itemCount: rows.length,
                itemBuilder: (context, index) {
                  final h = rows[index];
                  final ltp = store.priceOf(h.symbol);
                  final value = ltp * h.quantity;
                  final cost = h.averagePricePaise * h.quantity;
                  final rowPnl = value - cost;
                  final pct = cost == 0 ? 0.0 : rowPnl * 100 / cost;
                  final color = rowPnl >= 0 ? const Color(0xFF42C98A) : const Color(0xFFFF6474);
                  return Card(
                    key: ValueKey(h.symbol),
                    child: ListTile(
                      onTap: () => openTicket(context, h.symbol),
                      title: Row(children: [StockIdentity(symbol: h.symbol), Text('${h.quantity} shares', style: const TextStyle(fontSize: 11))]),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('Avg ${money(h.averagePricePaise)}  •  LTP ${money(ltp)}\nValue ${money(value)}',
                            style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      ),
                      trailing: Text('${signedMoney(rowPnl)}\n${signedPercent(pct)}',
                          textAlign: TextAlign.end, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  );
                },
              ),
      ),
    ]);
  }

  Widget _metric(String label, String value, {Color? color}) => Expanded(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 5),
      Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color), maxLines: 2),
    ]),
  );
}
