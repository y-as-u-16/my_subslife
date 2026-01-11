// This is a basic Flutter widget test for SubsLife app.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:subslife/main.dart';

void main() {
  testWidgets('SubsLife app loads without error', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SubsLifeApp());

    // Verify that the app loads without throwing an exception
    expect(find.byType(MaterialApp), findsOneWidget);
    
    // Wait for any async operations to complete
    await tester.pumpAndSettle();
    
    // Verify that some basic UI elements are present
    // This test just ensures the app starts successfully
    expect(find.byType(Scaffold), findsWidgets);
  });
}
