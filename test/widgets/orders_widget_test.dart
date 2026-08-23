import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/orders/orders_screen.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('OrdersScreen shows tabs', (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithMaterial(const OrdersScreen()));

    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
  });
}
