import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/ui/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<TextField> pumpField(WidgetTester tester, AppTextField field) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: field)));
    return tester.widget<TextField>(find.byType(TextField));
  }

  testWidgets('AppTextField turns IME learning and autocorrect off', (
    tester,
  ) async {
    final field = await pumpField(tester, const AppTextField());
    expect(field.enableIMEPersonalizedLearning, isFalse);
    expect(field.autocorrect, isFalse);
  });

  testWidgets('AppTextField obscure hides text and suggestions', (
    tester,
  ) async {
    final field = await pumpField(
      tester,
      const AppTextField(obscure: true, numeric: true, maxLength: 8),
    );
    expect(field.obscureText, isTrue);
    expect(field.enableSuggestions, isFalse);
    expect(field.keyboardType, TextInputType.number);
    expect(field.maxLength, 8);
    expect(field.enableIMEPersonalizedLearning, isFalse);
  });
}
