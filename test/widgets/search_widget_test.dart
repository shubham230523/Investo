import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/features/search/search_screen.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('SearchScreen shows search bar', (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithMaterial(const SearchScreen()));
    // Wait for stocks initialization in provider and settle initial layout
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(SearchBar), findsOneWidget);
    expect(find.text('Popular Searches'), findsOneWidget);
    
    // Use pump to avoid long-running animations causing settle timeout
    await tester.pump(const Duration(seconds: 1));
  });
}
