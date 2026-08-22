import '../models/portfolio.dart';

class AllocationItem {
  final String label;
  final double value;
  final double percentage;

  AllocationItem({
    required this.label,
    required this.value,
    required this.percentage,
  });
}

class PortfolioService {
  List<AllocationItem> getStockAllocation(Portfolio portfolio) {
    if (portfolio.holdings.isEmpty) return [];
    
    final total = portfolio.totalCurrentValue;
    return portfolio.holdings.map((h) {
      final value = h.currentValue;
      return AllocationItem(
        label: h.stock.symbol,
        value: value,
        percentage: (value / total) * 100,
      );
    }).toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  List<AllocationItem> getSectorAllocation(Portfolio portfolio) {
    if (portfolio.holdings.isEmpty) return [];

    final Map<String, double> sectorValues = {};
    for (final h in portfolio.holdings) {
      sectorValues[h.stock.sector] = (sectorValues[h.stock.sector] ?? 0) + h.currentValue;
    }

    final total = portfolio.totalCurrentValue;
    return sectorValues.entries.map((e) {
      return AllocationItem(
        label: e.key,
        value: e.value,
        percentage: (e.value / total) * 100,
      );
    }).toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  List<AllocationItem> getMarketCapAllocation(Portfolio portfolio) {
    if (portfolio.holdings.isEmpty) return [];

    final Map<String, double> capValues = {
      'Large Cap': 0,
      'Mid Cap': 0,
      'Small Cap': 0,
    };

    for (final h in portfolio.holdings) {
      // Simple logic for mock: Reliance/TCS/etc are Large, Zomato is Mid, others Small
      final mc = h.stock.marketCap;
      String category;
      if (mc > 100000) {
        category = 'Large Cap';
      } else if (mc > 20000) {
        category = 'Mid Cap';
      } else {
        category = 'Small Cap';
      }
      capValues[category] = (capValues[category] ?? 0) + h.currentValue;
    }

    final total = portfolio.totalCurrentValue;
    return capValues.entries
        .where((e) => e.value > 0)
        .map((e) {
          return AllocationItem(
            label: e.key,
            value: e.value,
            percentage: (e.value / total) * 100,
          );
        })
        .toList()
        ..sort((a, b) => b.value.compareTo(a.value));
  }
}
