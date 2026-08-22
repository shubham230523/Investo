enum IPOStatus { open, upcoming, closed }

class IPO {
  final String id;
  final String companyName;
  final String symbol;
  final String priceRange;
  final int lotSize;
  final DateTime openDate;
  final DateTime closeDate;
  final DateTime? listingDate;
  final String subscriptionStatus;
  final IPOStatus status;
  final String? description;
  final double? issueSize; // in Crores

  const IPO({
    required this.id,
    required this.companyName,
    required this.symbol,
    required this.priceRange,
    required this.lotSize,
    required this.openDate,
    required this.closeDate,
    this.listingDate,
    required this.subscriptionStatus,
    required this.status,
    this.description,
    this.issueSize,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'companyName': companyName,
      'symbol': symbol,
      'priceRange': priceRange,
      'lotSize': lotSize,
      'openDate': openDate.toIso8601String(),
      'closeDate': closeDate.toIso8601String(),
      'listingDate': listingDate?.toIso8601String(),
      'subscriptionStatus': subscriptionStatus,
      'status': status.name,
      'description': description,
      'issueSize': issueSize,
    };
  }

  factory IPO.fromJson(Map<String, dynamic> json) {
    return IPO(
      id: json['id'] as String,
      companyName: json['companyName'] as String,
      symbol: json['symbol'] as String,
      priceRange: json['priceRange'] as String,
      lotSize: json['lotSize'] as int,
      openDate: DateTime.parse(json['openDate'] as String),
      closeDate: DateTime.parse(json['closeDate'] as String),
      listingDate: json['listingDate'] != null ? DateTime.parse(json['listingDate'] as String) : null,
      subscriptionStatus: json['subscriptionStatus'] as String,
      status: IPOStatus.values.byName(json['status'] as String),
      description: json['description'] as String?,
      issueSize: (json['issueSize'] as num?)?.toDouble(),
    );
  }
}
