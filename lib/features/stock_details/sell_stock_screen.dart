import 'package:flutter/material.dart';

class SellStockScreen extends StatelessWidget {
  final String stockSymbol;

  const SellStockScreen({
    super.key,
    required this.stockSymbol,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sell $stockSymbol'),
      ),
      body: Center(
        child: Text('Sell $stockSymbol Placeholder'),
      ),
    );
  }
}
