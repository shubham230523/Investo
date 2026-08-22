import 'package:flutter/material.dart';

class StockDetailsScreen extends StatelessWidget {
  final String stockSymbol;

  const StockDetailsScreen({
    super.key,
    required this.stockSymbol,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(stockSymbol),
      ),
      body: Center(
        child: Text('Stock Details for $stockSymbol Placeholder'),
      ),
    );
  }
}
