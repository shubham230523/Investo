enum RiskLevel { low, moderate, high, veryHigh }

class MutualFund {
  final String id;
  final String name;
  final String category;
  final double nav;
  final double returns1Y;
  final double returns3Y;
  final double returns5Y;
  final RiskLevel risk;
  final double? expenseRatio;
  final double? fundSize; // in Crores
  final String? amc; // Asset Management Company

  const MutualFund({
    required this.id,
    required this.name,
    required this.category,
    required this.nav,
    required this.returns1Y,
    required this.returns3Y,
    required this.returns5Y,
    required this.risk,
    this.expenseRatio,
    this.fundSize,
    this.amc,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'nav': nav,
      'returns1Y': returns1Y,
      'returns3Y': returns3Y,
      'returns5Y': returns5Y,
      'risk': risk.name,
      'expenseRatio': expenseRatio,
      'fundSize': fundSize,
      'amc': amc,
    };
  }

  factory MutualFund.fromJson(Map<String, dynamic> json) {
    return MutualFund(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      nav: (json['nav'] as num).toDouble(),
      returns1Y: (json['returns1Y'] as num).toDouble(),
      returns3Y: (json['returns3Y'] as num).toDouble(),
      returns5Y: (json['returns5Y'] as num).toDouble(),
      risk: RiskLevel.values.byName(json['risk'] as String),
      expenseRatio: (json['expenseRatio'] as num?)?.toDouble(),
      fundSize: (json['fundSize'] as num?)?.toDouble(),
      amc: json['amc'] as String?,
    );
  }
}
