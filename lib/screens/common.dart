
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trading_models.dart';
import '../state/trading_store.dart';
import 'order_ticket_screen.dart';

String money(int paise) => '₹${(paise / 100).toStringAsFixed(2)}';

String signedMoney(int paise) =>
    '${paise >= 0 ? '+' : '-'}${money(paise.abs())}';

String signedPercent(double value) =>
    '${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}%';

Stock stockFor(String symbol) =>
    availableStocks.firstWhere((s) => s.symbol == symbol);

void openTicket(BuildContext context, String symbol) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => OrderTicketScreen(symbol: symbol),
    ),
  );
}

class PriceCell extends StatelessWidget {
  const PriceCell({
    super.key,
    required this.symbol,
    this.compact = false,
  });

  final String symbol;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Selector<TradingStore, List<int>>(
      selector: (_, store) => [
        store.priceOf(symbol),
        store.previousPriceOf(symbol),
        store.priceVersionOf(symbol),
      ],
      builder: (context, values, _) {
        final price = values[0];
        final previous = values[1];
        final up = price >= previous;

        final color = up
            ? const Color(0xFF42C98A)
            : const Color(0xFFFF6474);

        final stock = stockFor(symbol);
        final change = price - stock.initialPricePaise;

        final percent = stock.initialPricePaise == 0
            ? 0.0
            : change * 100 / stock.initialPricePaise;

        return TweenAnimationBuilder<double>(
          key: ValueKey(values[2]),
          tween: Tween<double>(begin: 0.18, end: 0),
          duration: const Duration(milliseconds: 550),
          builder: (context, flash, child) => Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: flash),
              borderRadius: BorderRadius.circular(7),
            ),
            child: child,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                money(price),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 13 : 15,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${signedMoney(change)}  ${signedPercent(percent)}',
                style: TextStyle(
                  fontSize: compact ? 10 : 11,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class StockIdentity extends StatelessWidget {
  const StockIdentity({
    super.key,
    required this.symbol,
  });

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final stock = stockFor(symbol);

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stock.symbol,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            stock.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
