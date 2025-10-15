import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tadoba_forest_guardian/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: TadobaForestGuardianApp()));

    // Verify that the login page is shown
    expect(find.text('Tadoba Forest Guardian'), findsOneWidget);
    expect(find.text('Protecting Wildlife, Empowering Communities'), findsOneWidget);
  });

  testWidgets('Login page has email and password fields', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: TadobaForestGuardianApp()));

    // Verify email and password fields exist
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
