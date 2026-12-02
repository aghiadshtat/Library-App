// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_lib/app.dart';

void main() {
  testWidgets('category filters search and All restores the full catalog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Book Library'), findsOneWidget);
    expect(find.text('The Hidden Library'), findsOneWidget);
    expect(find.text('A Journey Through Stars'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Science'));
    await tester.pumpAndSettle();

    expect(find.text('A Journey Through Stars'), findsOneWidget);
    expect(find.text('The Hidden Library'), findsNothing);

    await tester.enterText(find.byKey(const Key('book-search-field')), 'Stars');
    await tester.pumpAndSettle();

    expect(find.text('A Journey Through Stars'), findsOneWidget);
    expect(find.text('Little Worlds of Science'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();

    expect(find.text('The Hidden Library'), findsOneWidget);
    expect(find.text('A Journey Through Stars'), findsOneWidget);
    final searchField = tester.widget<TextField>(
      find.byKey(const Key('book-search-field')),
    );
    expect(searchField.controller!.text, isEmpty);
  });
}
