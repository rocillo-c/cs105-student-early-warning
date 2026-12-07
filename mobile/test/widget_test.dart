import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_risk/fields.dart';
import 'package:student_risk/main.dart';

void main() {
  test('number validation checks required, type and range', () {
    expect(validateNumber('', 15, 22), isNotNull);
    expect(validateNumber('abc', 15, 22), isNotNull);
    expect(validateNumber('16.5', 15, 22), isNotNull);
    expect(validateNumber('14', 15, 22), isNotNull);
    expect(validateNumber('23', 15, 22), isNotNull);
    expect(validateNumber('15', 15, 22), isNull);
    expect(validateNumber(' 22 ', 15, 22), isNull);
  });

  testWidgets('empty form shows an error on all 14 fields', (tester) async {
    await tester.pumpWidget(const StudentRiskApp());
    await tester.ensureVisible(find.text('Check risk'));
    await tester.tap(find.text('Check risk'));
    await tester.pump();
    expect(find.text('This field is required.'), findsNWidgets(14));
  });

  testWidgets('a completed form shows the mock result', (tester) async {
    await tester.pumpWidget(const StudentRiskApp());
    for (final field in formFields) {
      final finder = find.byKey(ValueKey(field.name));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      if (field.options == null) {
        await tester.enterText(finder, '${field.min}');
      } else {
        await tester.tap(finder);
        await tester.pumpAndSettle();
        await tester.tap(find.text(field.options!.values.first).last);
        await tester.pumpAndSettle();
      }
    }
    await tester.ensureVisible(find.text('Check risk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check risk'));
    await tester.pump();
    expect(find.text('Checking...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Sample result (mock)'), findsOneWidget);
  });
}
