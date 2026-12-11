import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/trading_store.dart';
import 'screens/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = TradingStore();
  await store.initialize();
  runApp(
    ChangeNotifierProvider.value(
      value: store,
      child: const TradingApp(),
    ),
  );
}

class TradingApp extends StatelessWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF6759D6);
    return MaterialApp(
      title: '021 Trading',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF101116),
        cardColor: const Color(0xFF1A1C24),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF101116), centerTitle: false),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF20222B),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
      home: const HomeShell(),
    );
  }
}
