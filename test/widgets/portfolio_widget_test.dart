import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/portfolio/portfolio_screen.dart';
import 'package:stockx/app/providers/stock_provider.dart';
import 'package:stockx/models/portfolio.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('PortfolioScreen shows empty state when no holdings', (WidgetTester tester) async {
    final overrides = [
      portfolioProvider.overrideWith((ref) => const Portfolio(holdings: [])),
    ];

    await tester.pumpWidget(wrapWithMaterial(const PortfolioScreen(), overrides: overrides));
    await tester.pumpAndSettle();

    expect(find.text('No Holdings Yet'), findsOneWidget);
  });
}
