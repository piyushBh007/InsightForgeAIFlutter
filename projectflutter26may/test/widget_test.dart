import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:insightforge_ai/main.dart';

void main() {
  testWidgets('InsightForge AI App Smoke Test', (WidgetTester tester) async {
    // Build our app under ProviderScope and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    // Verify that the title/logo is present on screen
    expect(find.text('InsightForge AI'), findsOneWidget);
  });
}
