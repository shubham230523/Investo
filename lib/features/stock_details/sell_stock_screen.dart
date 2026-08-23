import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/auth_provider.dart';
import '../../app/providers/stock_provider.dart';
import '../../app/providers/trade_provider.dart';
import '../../models/order.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/widgets/trade_success_sheet.dart';
import '../../core/utils/responsive_layout.dart';

class SellStockScreen extends ConsumerStatefulWidget {
  final String stockSymbol;

  const SellStockScreen({
    super.key,
    required this.stockSymbol,
  });

  @override
  ConsumerState<SellStockScreen> createState() => _SellStockScreenState();
}

class _SellStockScreenState extends ConsumerState<SellStockScreen> {
  final _quantityController = TextEditingController(text: '1');
  final _priceController = TextEditingController();
  OrderType _orderType = OrderType.market;
  double _brokerage = 0;
  double _taxes = 0;
  double _total = 0;
  double _estimatedAmount = 0;

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _calculateCosts(double currentPrice) {
    final qty = double.tryParse(_quantityController.text) ?? 0;
    final price = _orderType == OrderType.market 
        ? currentPrice 
        : (double.tryParse(_priceController.text) ?? 0);
    
    _estimatedAmount = qty * price;
    _brokerage = _estimatedAmount * 0.0005; // 0.05%
    _taxes = _estimatedAmount * 0.0001; // 0.01%
    _total = _estimatedAmount - _brokerage - _taxes; // Charges deducted from proceeds
  }

  Future<void> _placeOrder(double currentPrice, double availableQty) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final qty = double.tryParse(_quantityController.text) ?? 0;
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity')),
      );
      return;
    }

    if (qty > availableQty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Insufficient shares. Available: ${availableQty.toInt()}')),
      );
      return;
    }

    final price = _orderType == OrderType.market 
        ? currentPrice 
        : (double.tryParse(_priceController.text) ?? 0);

    await ref.read(tradeExecutionProvider).sellStock(
      symbol: widget.stockSymbol,
      quantity: qty,
      price: price,
      type: _orderType,
      totalProceeds: _total,
    );

    if (mounted) {
      context.pop();
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => TradeSuccessSheet(
          symbol: widget.stockSymbol,
          side: 'Sell',
          quantity: qty,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final stockAsync = ref.watch(stockBySymbolProvider(widget.stockSymbol));
    final holdingsAsync = ref.watch(holdingsProvider);

    return stockAsync.when(
      data: (stock) {
        if (stock == null) return const Scaffold(body: Center(child: Text('Stock not found')));

        return holdingsAsync.when(
          data: (holdings) {
            final holding = holdings.where((h) => h.stock.symbol == widget.stockSymbol).firstOrNull;
            final availableQty = holding?.quantity ?? 0;

            if (_orderType == OrderType.market && _priceController.text.isEmpty) {
              _priceController.text = stock.currentPrice.toStringAsFixed(2);
            }

            _calculateCosts(stock.currentPrice);

            return Scaffold(
              appBar: AppBar(
                title: Text('Sell ${stock.symbol}'),
              ),
              body: MaxWidthContainer(
                maxWidth: 600,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStockHeader(stock),
                      const SizedBox(height: 32),
                      _buildHoldingInfo(availableQty),
                      const SizedBox(height: 32),
                      _buildOrderForm(stock.currentPrice),
                      const SizedBox(height: 32),
                      _buildSummary(),
                      const SizedBox(height: 48),
                      ElevatedButton(
                        onPressed: availableQty > 0 ? () => _placeOrder(stock.currentPrice, availableQty) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.stockDown,
                          minimumSize: const Size.fromHeight(56),
                        ),
                        child: const Text('SELL'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          loading: () => const Scaffold(body: LoadingWidget()),
          error: (err, _) => const Scaffold(body: AppErrorWidget(message: 'Error loading holdings')),
        );
      },
      loading: () => const Scaffold(body: LoadingWidget()),
      error: (err, _) => const Scaffold(body: AppErrorWidget(message: 'Error loading stock')),
    );
  }

  Widget _buildStockHeader(dynamic stock) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(stock.name, style: AppTypography.labelLarge),
            Text('Current Price', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          ],
        ),
        Text(
          '₹${stock.currentPrice.toStringAsFixed(2)}',
          style: AppTypography.h3.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildHoldingInfo(double quantity) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withAlpha(10),
        borderRadius: AppRadius.bM,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Available for Sell', style: AppTypography.bodyMedium),
          Text(
            '${quantity.toInt()} Shares',
            style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderForm(double currentPrice) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order Type', style: AppTypography.labelMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildOrderTypeChip(OrderType.market, 'Market'),
            const SizedBox(width: 12),
            _buildOrderTypeChip(OrderType.limit, 'Limit'),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quantity', style: AppTypography.labelMedium),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: '0'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_orderType == OrderType.market ? 'Market Price' : 'Limit Price', style: AppTypography.labelMedium),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _priceController,
                    enabled: _orderType == OrderType.limit,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: '0.00'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderTypeChip(OrderType type, String label) {
    final isSelected = _orderType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _orderType = type);
      },
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary),
    );
  }

  Widget _buildSummary() {
    return Column(
      children: [
        _buildSummaryRow('Estimated Proceeds', _estimatedAmount),
        _buildSummaryRow('Brokerage (0.05%)', _brokerage),
        _buildSummaryRow('Taxes (0.01%)', _taxes),
        const Divider(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Total Receivable', style: AppTypography.labelLarge),
            Text(
              '₹${_total.toStringAsFixed(2)}',
              style: AppTypography.labelLarge.copyWith(color: AppColors.primary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          Text('₹${value.toStringAsFixed(2)}', style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}
