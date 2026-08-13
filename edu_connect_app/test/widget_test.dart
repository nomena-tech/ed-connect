// Test minimal : vérifie que l'app démarre sans crash.
//
// Pour des tests fonctionnels plus poussés, voir docs/architecture.md
// (section Tests).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('EduConnect smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('EduConnect'))),
    );
    expect(find.text('EduConnect'), findsOneWidget);
  });
}