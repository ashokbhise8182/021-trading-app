import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trading_models.dart';
import '../state/trading_store.dart';
import 'common.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.read<TradingStore>();
    final tickRate = context.select<TradingStore, int>((value) => value.ticksPerSecondPerStock);
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Mock market feed', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(children: [
                const Text('Ticks / second / stock'),
                const Spacer(),
                Text('${tickRate}x', style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
              Slider(
                value: tickRate.toDouble(),
                min: 1, max: 10, divisions: 9,
                label: '${tickRate}x',
                onChanged: (value) => store.setTickRate(value.round()),
              ),
              Text('Stress mode: ${tickRate * availableStocks.length} ticks/sec overall',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11)),
            ]),
          ),
        ),
        const SectionTitle('NSE instruments'),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            itemCount: availableStocks.length,
            itemBuilder: (context, index) {
              final stock = availableStocks[index];
              return Card(
                key: ValueKey(stock.symbol),
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  onTap: () => openTicket(context, stock.symbol),
                  leading: CircleAvatar(radius: 17, child: Text('${index + 1}', style: const TextStyle(fontSize: 12))),
                  title: Row(children: [StockIdentity(symbol: stock.symbol), PriceCell(symbol: stock.symbol, compact: true)]),
                  trailing: const Icon(Icons.chevron_right, size: 18),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
