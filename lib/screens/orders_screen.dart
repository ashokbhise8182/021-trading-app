import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/trading_store.dart';
import 'common.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.select<TradingStore, List>((store) => store.orders);
    if (orders.isEmpty) return const Center(child: Text('No orders placed yet.'));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final isBuy = order.side == 'BUY';
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isBuy ? const Color(0x2242C98A) : const Color(0x22FF6474),
              child: Icon(isBuy ? Icons.add : Icons.remove, color: isBuy ? const Color(0xFF42C98A) : const Color(0xFFFF6474)),
            ),
            title: Text('${order.side} ${order.symbol}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${order.quantity} shares • ${money(order.executionPricePaise)} each\n${order.createdAt.toLocal()}',
                style: const TextStyle(fontSize: 11)),
            trailing: Text(money(order.totalPaise), style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        );
      },
    );
  }
}
