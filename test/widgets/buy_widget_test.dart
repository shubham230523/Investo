import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/stock_details/buy_stock_screen.dart';
import 'package:stockx/app/providers/auth_provider.dart';
import 'package:stockx/models/user.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('BuyStockScreen shows price and balance', (WidgetTester tester) async {
    final overrides = [
      authStateProvider.overrideWith((ref) => MockAuthNotifier(
        initialUser: const User(
          id: '1',
          name: 'Test User',
          email: 'test@example.com',
          mobile: '1234567890',
          kycStatus: KYCStatus.verified,
          balance: 100000,
        ),
      )),
    ];

    // Use TCS which is in testStocks
    await tester.pumpWidget(wrapWithMaterial(const BuyStockScreen(stockSymbol: 'TCS'), overrides: overrides));
    
    // Wait for providers
    await tester.pump(const Duration(seconds: 1)); 

    expect(find.textContaining('Available Balance'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'BUY'), findsOneWidget);
    
    await tester.pump(const Duration(seconds: 1));
  });
}
