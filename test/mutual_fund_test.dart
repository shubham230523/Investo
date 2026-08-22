import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/models/mutual_fund.dart';

void main() {
  group('MutualFund Model Tests', () {
    test('MutualFund should create with correct values', () {
      const fund = MutualFund(
        id: '1',
        name: 'Test Fund',
        category: 'Large Cap',
        nav: 100.0,
        returns1Y: 10.0,
        returns3Y: 30.0,
        returns5Y: 50.0,
        risk: RiskLevel.moderate,
      );

      expect(fund.id, '1');
      expect(fund.name, 'Test Fund');
      expect(fund.risk, RiskLevel.moderate);
    });

    test('MutualFund should serialize to and from JSON', () {
      const fund = MutualFund(
        id: 'json_test',
        name: 'JSON Fund',
        category: 'Mid Cap',
        nav: 50.0,
        returns1Y: 15.0,
        returns3Y: 45.0,
        returns5Y: 75.0,
        risk: RiskLevel.high,
      );

      final json = fund.toJson();
      final fromJson = MutualFund.fromJson(json);

      expect(fromJson.id, fund.id);
      expect(fromJson.category, fund.category);
      expect(fromJson.nav, fund.nav);
    });
  });
}
