import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/trading_store.dart';
import 'common.dart';
import 'confirmation_screen.dart';

class OrderTicketScreen extends StatefulWidget {
  const OrderTicketScreen({super.key, required this.symbol});
  final String symbol;

  @override
  State<OrderTicketScreen> createState() => _OrderTicketScreenState();
}

class _OrderTicketScreenState extends State<OrderTicketScreen> {
  final quantityController = TextEditingController(text: '1');
  String side = 'BUY';
  String? error;

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TradingStore>();
    final price = store.priceOf(widget.symbol);
    final quantity = int.tryParse(quantityController.text) ?? 0;
    final projected = quantity > 0 ? price * quantity : 0;
    final held = store.holdings[widget.symbol]?.quantity ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Order ticket')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.symbol, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(stockFor(widget.symbol).name, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ])),
              PriceCell(symbol: widget.symbol),
            ]),
          )),
          const SizedBox(height: 18),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'BUY', label: Text('Buy'), icon: Icon(Icons.add_circle_outline)),
              ButtonSegment(value: 'SELL', label: Text('Sell'), icon: Icon(Icons.remove_circle_outline)),
            ],
            selected: {side},
            onSelectionChanged: (values) => setState(() { side = values.first; error = null; }),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: quantityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Quantity (whole shares)',
              helperText: side == 'SELL' ? 'Available to sell: $held shares' : 'Enter a positive whole number',
            ),
            onChanged: (_) => setState(() => error = null),
          ),
          const SizedBox(height: 18),
          Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              _line('Live market price', money(price)),
              _line('Quantity', quantity.toString()),
              const Divider(height: 22),
              _line('Estimated order value', money(projected), strong: true),
              _line('Available wallet', money(store.walletBalancePaise)),
            ]),
          )),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error!, style: const TextStyle(color: Color(0xFFFF6474))),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              final parsed = int.tryParse(quantityController.text.trim());
              if (parsed == null || parsed <= 0) {
                setState(() => error = 'Enter a valid positive whole-number quantity.');
                return;
              }
              final result = store.placeOrder(symbol: widget.symbol, side: side, quantity: parsed);
              if (!result.success) {
                setState(() => error = result.message);
                return;
              }
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (_) => ConfirmationScreen(order: result.order!),
              ));
            },
            child: Text('Place ${side == 'BUY' ? 'Buy' : 'Sell'} order'),
          ),
          const SizedBox(height: 10),
          Text('Execution uses the latest LTP at the moment you submit.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _line(String label, String value, {bool strong = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Expanded(child: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))),
      Text(value, style: TextStyle(fontWeight: strong ? FontWeight.bold : FontWeight.w500, fontSize: strong ? 17 : 14)),
    ]),
  );
}
