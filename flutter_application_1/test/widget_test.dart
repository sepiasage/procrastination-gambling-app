// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('App builds successfully', (WidgetTester tester) async {
    // Comments document: pump the real app so template-only test assumptions
    // cannot refer to a class that does not exist.
    await tester.pumpWidget(const MainApp());

    // Verify the app creates its MaterialApp shell.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
