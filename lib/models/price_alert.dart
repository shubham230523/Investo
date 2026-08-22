enum AlertCondition { greaterThan, lessThan }

class PriceAlert {
  final String id;
  final String symbol;
  final double targetPrice;
  final AlertCondition condition;
  final bool isEnabled;
  final bool isTriggered;
  final DateTime createdAt;

  const PriceAlert({
    required this.id,
    required this.symbol,
    required this.targetPrice,
    required this.condition,
    this.isEnabled = true,
    this.isTriggered = false,
    required this.createdAt,
  });

  PriceAlert copyWith({
    String? id,
    String? symbol,
    double? targetPrice,
    AlertCondition? condition,
    bool? isEnabled,
    bool? isTriggered,
    DateTime? createdAt,
  }) {
    return PriceAlert(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      targetPrice: targetPrice ?? this.targetPrice,
      condition: condition ?? this.condition,
      isEnabled: isEnabled ?? this.isEnabled,
      isTriggered: isTriggered ?? this.isTriggered,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'targetPrice': targetPrice,
      'condition': condition.name,
      'isEnabled': isEnabled,
      'isTriggered': isTriggered,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PriceAlert.fromJson(Map<String, dynamic> json) {
    return PriceAlert(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      targetPrice: (json['targetPrice'] as num).toDouble(),
      condition: AlertCondition.values.byName(json['condition'] as String),
      isEnabled: json['isEnabled'] as bool,
      isTriggered: json['isTriggered'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
