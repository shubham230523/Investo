import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/auth/login_screen.dart';
import 'package:stockx/app/providers/auth_provider.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('LoginScreen shows form fields', (WidgetTester tester) async {
    final overrides = [
      authStateProvider.overrideWith((ref) => MockAuthNotifier()),
    ];

    await tester.pumpWidget(wrapWithMaterial(const LoginScreen(), overrides: overrides));
    await tester.pump(); 

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Email or Mobile'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    
    await tester.pump(const Duration(seconds: 1));
  });
}
