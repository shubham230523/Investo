import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers/trade_provider.dart';
import '../../models/transaction.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/widgets/empty_widget.dart';
import '../../core/utils/responsive_layout.dart';
import './widgets/transaction_tile.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    final filteredTransactions = _filterTransactions(transactions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
      ),
      body: MaxWidthContainer(
        maxWidth: 800,
        child: Column(
          children: [
            _buildFilters(),
            Expanded(
              child: filteredTransactions.isEmpty
                  ? const EmptyWidget(
                      title: 'No Transactions',
                      message: 'Your financial history will appear here.',
                      icon: Icons.history_rounded,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.m),
                      itemCount: filteredTransactions.length,
                      itemBuilder: (context, index) =>
                          TransactionTile(transaction: filteredTransactions[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final filters = ['All', 'Buy', 'Sell', 'Deposits', 'Withdrawals'];
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: 8),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (val) {
                if (val) setState(() => _selectedFilter = filter);
              },
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontSize: 12,
              ),
              showCheckmark: false,
              shape: RoundedRectangleBorder(borderRadius: AppRadius.bM),
            ),
          );
        },
      ),
    );
  }

  List<Transaction> _filterTransactions(List<Transaction> transactions) {
    switch (_selectedFilter) {
      case 'Buy':
        return transactions.where((t) => t.type == TransactionType.buy).toList();
      case 'Sell':
        return transactions.where((t) => t.type == TransactionType.sell).toList();
      case 'Deposits':
        return transactions.where((t) => t.type == TransactionType.deposit).toList();
      case 'Withdrawals':
        return transactions.where((t) => t.type == TransactionType.withdraw).toList();
      default:
        return transactions;
    }
  }
}
