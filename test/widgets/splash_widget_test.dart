import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/splash/splash_screen.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('SplashScreen shows brand name', (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithMaterial(const SplashScreen()));
    
    expect(find.text('INVESTO'), findsOneWidget);
    expect(find.text('Invest in your future'), findsOneWidget);
    
    // We don't pumpAndSettle here because of infinite shimmer
    await tester.pump(const Duration(seconds: 1));
  });
}
