enum StockTimeframe {
  oneDay('1D'),
  oneWeek('1W'),
  oneMonth('1M'),
  threeMonths('3M'),
  sixMonths('6M'),
  oneYear('1Y'),
  fiveYears('5Y'),
  max('MAX');

  final String label;
  const StockTimeframe(this.label);
}
