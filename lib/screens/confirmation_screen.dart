import 'package:flutter/material.dart';

import '../models/trading_models.dart';
import 'common.dart';

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.order});
  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order confirmation'), automaticallyImplyLeading: false),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.check_circle, color: Color(0xFF42C98A), size: 68),
            const SizedBox(height: 16),
            const Text('Order executed', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('${order.side} ${order.quantity} ${order.symbol}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _row('Execution price', money(order.executionPricePaise)),
                _row('Quantity', '${order.quantity}'),
                _row('Total value', money(order.totalPaise)),
                _row('Order ID', order.id),
              ]),
            )),
            const SizedBox(height: 20),
            FilledButton(onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst), child: const Text('Back to dashboard')),
          ]),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [Expanded(child: Text(label)), Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600)))]),
  );
}
