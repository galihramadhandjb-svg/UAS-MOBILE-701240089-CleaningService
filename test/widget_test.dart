import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madanclean/main.dart';

void main() {
  testWidgets('MadanClean app dapat ditampilkan',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MadanCleanApp());

    await tester.pumpAndSettle();

    expect(find.text('MadanClean'), findsWidgets);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
