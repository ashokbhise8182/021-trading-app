class Stock {
  const Stock({
    required this.symbol,
    required this.name,
    required this.initialPricePaise,
  });

  final String symbol;
  final String name;
  final int initialPricePaise;
}

const List<Stock> availableStocks = [
  Stock(symbol: 'RELIANCE', name: 'Reliance Industries', initialPricePaise: 292450),
  Stock(symbol: 'TCS', name: 'Tata Consultancy Services', initialPricePaise: 384275),
  Stock(symbol: 'INFY', name: 'Infosys', initialPricePaise: 184650),
  Stock(symbol: 'HDFCBANK', name: 'HDFC Bank', initialPricePaise: 169825),
  Stock(symbol: 'ICICIBANK', name: 'ICICI Bank', initialPricePaise: 128450),
  Stock(symbol: 'SBIN', name: 'State Bank of India', initialPricePaise: 84250),
  Stock(symbol: 'ITC', name: 'ITC Limited', initialPricePaise: 46875),
  Stock(symbol: 'LT', name: 'Larsen & Toubro', initialPricePaise: 362550),
  Stock(symbol: 'BHARTIARTL', name: 'Bharti Airtel', initialPricePaise: 186375),
  Stock(symbol: 'AXISBANK', name: 'Axis Bank', initialPricePaise: 119825),
];

class Watchlist {
  Watchlist({required this.id, required this.name, required this.symbols});

  final String id;
  String name;
  final List<String> symbols;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'symbols': symbols};

  factory Watchlist.fromJson(Map<String, dynamic> json) => Watchlist(
        id: json['id'] as String,
        name: json['name'] as String,
        symbols: List<String>.from(json['symbols'] as List? ?? const []),
      );
}

class Holding {
  Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePricePaise,
  });

  final String symbol;
  int quantity;
  int averagePricePaise;

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'averagePricePaise': averagePricePaise,
      };

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
        symbol: json['symbol'] as String,
        quantity: json['quantity'] as int,
        averagePricePaise: json['averagePricePaise'] as int,
      );
}

class TradeOrder {
  TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.totalPaise,
    required this.createdAt,
  });

  final String id;
  final String symbol;
  final String side;
  final int quantity;
  final int executionPricePaise;
  final int totalPaise;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'side': side,
        'quantity': quantity,
        'executionPricePaise': executionPricePaise,
        'totalPaise': totalPaise,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TradeOrder.fromJson(Map<String, dynamic> json) => TradeOrder(
        id: json['id'] as String,
        symbol: json['symbol'] as String,
        side: json['side'] as String,
        quantity: json['quantity'] as int,
        executionPricePaise: json['executionPricePaise'] as int,
        totalPaise: json['totalPaise'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class OrderResult {
  const OrderResult({required this.success, required this.message, this.order});
  final bool success;
  final String message;
  final TradeOrder? order;
}
