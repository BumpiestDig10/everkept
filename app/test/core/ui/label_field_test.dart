import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/ui/label_field.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Future<List<String>> _pump(
  WidgetTester tester, {
  List<String> labels = const ['City Hospital', 'Other Clinic', 'Apollo'],
  String value = '',
}) async {
  final changes = <String>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: LabelField(
            labels: labels,
            value: value,
            labelText: 'Hospital',
            onChanged: changes.add,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return changes;
}

void main() {
  testWidgets('the drop-down shows the saved labels that match what is typed', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    // Focused and empty: every saved label.
    expect(find.text('City Hospital'), findsOneWidget);
    expect(find.text('Other Clinic'), findsOneWidget);
    expect(find.text('Apollo'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'cit');
    await tester.pump();
    expect(find.text('City Hospital'), findsOneWidget);
    expect(find.text('Other Clinic'), findsNothing);
    // "cit" is not a saved label, so it can be added.
    expect(find.text("+ Add 'cit'"), findsOneWidget);
  });

  testWidgets('choosing a suggestion sets the text', (tester) async {
    final changes = await _pump(tester);
    await tester.enterText(find.byType(TextField), 'cit');
    await tester.pump();
    await tester.tap(find.text('City Hospital'));
    await tester.pump();
    expect(changes.last, 'City Hospital');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'City Hospital',
    );
  });

  testWidgets('a new value is offered as + Add and keeps what was typed', (
    tester,
  ) async {
    final changes = await _pump(tester);
    await tester.enterText(find.byType(TextField), 'New Place');
    await tester.pump();
    expect(find.text("+ Add 'New Place'"), findsOneWidget);
    await tester.tap(find.text("+ Add 'New Place'"));
    await tester.pump();
    expect(changes.last, 'New Place');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'New Place',
    );
  });

  testWidgets('a value that is a saved label (ignoring case) has no + Add', (
    tester,
  ) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'city  hospital');
    await tester.pump();
    expect(find.textContaining('+ Add'), findsNothing);
  });

  testWidgets('typing reports every change to the form', (tester) async {
    final changes = await _pump(tester);
    await tester.enterText(find.byType(TextField), 'abc');
    expect(changes, ['abc']);
  });
}
