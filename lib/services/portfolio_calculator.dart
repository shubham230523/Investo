import '../models/holding.dart';

class PortfolioCalculator {
  static double calculateCurrentValue(double quantity, double currentPrice) {
    return quantity * currentPrice;
  }

  static double calculateInvestedValue(double quantity, double averagePrice) {
    return quantity * averagePrice;
  }

  static double calculateProfitLoss(double currentValue, double investedValue) {
    return currentValue - investedValue;
  }

  static double calculateProfitLossPercentage(double profitLoss, double investedValue) {
    if (investedValue == 0) return 0;
    return (profitLoss / investedValue) * 100;
  }

  static double calculateTotalCurrentValue(List<Holding> holdings) {
    return holdings.fold(0, (sum, h) => sum + h.currentValue);
  }

  static double calculateTotalInvestedValue(List<Holding> holdings) {
    return holdings.fold(0, (sum, h) => sum + h.investedValue);
  }
}
