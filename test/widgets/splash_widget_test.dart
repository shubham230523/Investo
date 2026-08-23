import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/splash/splash_screen.dart';
import 'package:stockx/app/providers/startup_provider.dart';
import 'dart:async';
import 'widget_test_helper.dart';

void main() {
  testWidgets('SplashScreen shows brand name', (WidgetTester tester) async {
    final completer = Completer<void>();
    final overrides = [
      // startupProvider should stay loading during UI check to avoid navigation
      startupProvider.overrideWith((ref) => completer.future),
    ];

    await tester.pumpWidget(wrapWithMaterial(const SplashScreen(), overrides: overrides));
    
    expect(find.text('INVESTO'), findsOneWidget);
    expect(find.text('Invest in your future'), findsOneWidget);
    
    // We don't pumpAndSettle here because of infinite shimmer
    await tester.pump(const Duration(seconds: 1));
  });
}
