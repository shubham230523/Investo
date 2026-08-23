import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/stock_details/stock_details_screen.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('StockDetailsScreen show loading then data', (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithMaterial(const StockDetailsScreen(stockSymbol: 'TCS')));

    // Initially might show loading
    // TCS should be in testStocks provided by helper
    await tester.pump(const Duration(seconds: 1));
    
    expect(find.text('TCS'), findsOneWidget);
    
    // Settle any remaining animations
    await tester.pump(const Duration(seconds: 1));
  });
}
