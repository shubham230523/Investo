import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/home/home_screen.dart';
import 'package:stockx/app/providers/auth_provider.dart';
import 'package:stockx/app/providers/stock_provider.dart';
import 'package:stockx/models/portfolio.dart';
import 'package:stockx/models/user.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('HomeScreen shows user greeting and portfolio', (WidgetTester tester) async {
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
      portfolioProvider.overrideWith((ref) => const Portfolio(holdings: [])),
    ];

    await tester.pumpWidget(wrapWithMaterial(const HomeScreen(), overrides: overrides));
    await tester.pump();
    
    expect(find.textContaining('Test'), findsOneWidget);
    expect(find.textContaining('Good Morning'), findsOneWidget);
    
    await tester.pump(const Duration(seconds: 1));
  });
}
