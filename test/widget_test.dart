import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:daily_quote_app/main.dart';

void main() {
  testWidgets('Daily Quote App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(DailyQuoteApp());
    
    // Wait for splash screen to complete
    await tester.pumpAndSettle(Duration(seconds: 3));

    // Verify that we can find the main navigation elements
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
