import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/onboarding/onboarding_screen.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('OnboardingScreen can navigate pages', (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithMaterial(const OnboardingScreen()));

    expect(find.text('Invest with confidence'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Understand the market'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Build your future'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
