enum IPOStatus { open, upcoming, closed }

class IPO {
  final String companyName;
  final String symbol;
  final double issuePrice;
  final String dateRange;
  final IPOStatus status;

  const IPO({
    required this.companyName,
    required this.symbol,
    required this.issuePrice,
    required this.dateRange,
    required this.status,
  });
}
