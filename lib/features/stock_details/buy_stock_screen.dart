import 'package:flutter/material.dart';

class BuyStockScreen extends StatelessWidget {
  final String stockSymbol;

  const BuyStockScreen({
    super.key,
    required this.stockSymbol,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Buy $stockSymbol'),
      ),
      body: Center(
        child: Text('Buy $stockSymbol Placeholder'),
      ),
    );
  }
}
