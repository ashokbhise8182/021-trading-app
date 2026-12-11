
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trading_models.dart';
import '../state/trading_store.dart';
import 'common.dart';

class WatchlistsScreen extends StatefulWidget {
  const WatchlistsScreen({super.key});

  @override
  State<WatchlistsScreen> createState() => _WatchlistsScreenState();
}

class _WatchlistsScreenState extends State<WatchlistsScreen> {
  String? selectedId;

  Future<String?> _askName(String title, [String initial = '']) async {
    final controller = TextEditingController(text: initial);

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Watchlist name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();
    return result;
  }

  Future<void> _pickStock(
    TradingStore store,
    Watchlist list,
  ) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'Add a stock',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            for (final stock in availableStocks)
              ListTile(
                title: Text(stock.symbol),
                subtitle: Text(stock.name),
                trailing: list.symbols.contains(stock.symbol)
                    ? const Icon(Icons.check, color: Colors.green)
                    : const Icon(Icons.add),
                enabled: !list.symbols.contains(stock.symbol),
                onTap: () => Navigator.pop(context, stock.symbol),
              ),
          ],
        ),
      ),
    );

    if (selected != null) {
      await store.addStock(list.id, selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<TradingStore>();

    context.select<TradingStore, String>(
      (s) => jsonEncode(
        s.watchlists.map((w) => w.toJson()).toList(),
      ),
    );

    if (store.watchlists.isNotEmpty &&
        !store.watchlists.any((e) => e.id == selectedId)) {
      selectedId = store.watchlists.first.id;
    }

    final list = store.watchlists.firstWhere(
      (e) => e.id == selectedId,
      orElse: () => store.watchlists.first,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: list.id,
                  decoration: const InputDecoration(
                    labelText: 'Select watchlist',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: store.watchlists
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.id,
                          child: Text(e.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => selectedId = value);
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Create watchlist',
                onPressed: () async {
                  final name = await _askName('New watchlist');
                  if (name != null) {
                    await store.createWatchlist(name);
                  }
                },
                icon: const Icon(Icons.add),
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'rename') {
                    final name = await _askName(
                      'Rename watchlist',
                      list.name,
                    );

                    if (name != null) {
                      await store.renameWatchlist(list.id, name);
                    }
                  } else if (value == 'delete') {
                    if (store.watchlists.length > 1) {
                      await store.deleteWatchlist(list.id);
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'rename',
                    child: Text('Rename'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
        SectionTitle(
          'Your stocks',
          trailing: TextButton.icon(
            onPressed: () => _pickStock(store, list),
            icon: const Icon(Icons.add, size: 17),
            label: const Text('Add stock'),
          ),
        ),
        Expanded(
          child: list.symbols.isEmpty
              ? const Center(
                  child: Text(
                    'This watchlist is empty. Add a stock to get started.',
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: list.symbols.length,
                  onReorderItem: (oldIndex, newIndex) {
                    store.reorderStock(
                      list.id,
                      oldIndex,
                      newIndex,
                    );
                  },
                  itemBuilder: (context, index) {
                    final symbol = list.symbols[index];

                    return Card(
                      key: ValueKey('${list.id}-$symbol'),
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      child: ListTile(
                        onTap: () => openTicket(context, symbol),
                        leading: const Icon(
                          Icons.drag_handle,
                          color: Colors.white38,
                        ),
                        title: Row(
                          children: [
                            StockIdentity(symbol: symbol),
                            PriceCell(
                              symbol: symbol,
                              compact: true,
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (_) {
                            store.removeStock(list.id, symbol);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'remove',
                              child: Text('Remove'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
