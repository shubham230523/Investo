import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/models/ipo.dart';

void main() {
  group('IPO Model Tests', () {
    test('IPO should create with correct values', () {
      final now = DateTime.now();
      final ipo = IPO(
        id: '1',
        companyName: 'Test IPO',
        symbol: 'TEST',
        priceRange: '100-200',
        lotSize: 10,
        openDate: now,
        closeDate: now,
        subscriptionStatus: '1.0x',
        status: IPOStatus.open,
      );

      expect(ipo.id, '1');
      expect(ipo.companyName, 'Test IPO');
      expect(ipo.status, IPOStatus.open);
    });

    test('IPO should serialize to and from JSON', () {
      final now = DateTime.now();
      final ipo = IPO(
        id: 'json_test',
        companyName: 'JSON IPO',
        symbol: 'JSON',
        priceRange: '500-600',
        lotSize: 50,
        openDate: now,
        closeDate: now,
        subscriptionStatus: '2.5x',
        status: IPOStatus.upcoming,
      );

      final json = ipo.toJson();
      final fromJson = IPO.fromJson(json);

      expect(fromJson.id, ipo.id);
      expect(fromJson.companyName, ipo.companyName);
      expect(fromJson.openDate.toIso8601String(), ipo.openDate.toIso8601String());
    });
  });
}
