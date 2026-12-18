import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/labels/domain/label.dart';
import 'package:health_journal/features/labels/providers.dart';
import 'package:health_journal/features/labels/ui/labels_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';
import '../../helpers/fake_labels_repository.dart';

Label _l(String id, LabelType type, String value) =>
    Label(id: id, type: type, value: value);

Future<void> _pump(WidgetTester tester, FakeLabelsRepository repo) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [labelsRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LabelsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The rename dialog focuses its field; its blinking cursor keeps
/// `pumpAndSettle` from finishing, so pump by hand.
Future<void> _openDialog(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('WT-LBL-01 the tabs list the labels A to Z', (tester) async {
    final repo = FakeLabelsRepository([
      _l('1', LabelType.hospital, 'City Hospital'),
      _l('2', LabelType.hospital, 'Apollo Clinic'),
      _l('3', LabelType.doctor, 'Dr Test'),
      _l('4', LabelType.medicineName, 'Medicine A'),
      _l('5', LabelType.activity, 'Cycling'),
      _l('6', LabelType.symptomSection, 'Triggers'),
    ]);
    await _pump(tester, repo);
    expect(find.text('Manage labels'), findsOneWidget);
    expect(
      find.text('Changing a label does not change records you already saved.'),
      findsOneWidget,
    );
    for (final tab in [
      'Hospitals',
      'Doctors',
      'Medicines',
      'Activities',
      'Symptom sections',
    ]) {
      expect(find.text(tab), findsOneWidget, reason: tab);
    }

    // Hospitals first, A to Z.
    final apollo = tester.getTopLeft(find.text('Apollo Clinic')).dy;
    final city = tester.getTopLeft(find.text('City Hospital')).dy;
    expect(apollo, lessThan(city));
    expect(find.text('Dr Test'), findsNothing);

    await tester.tap(find.text('Doctors'));
    await tester.pumpAndSettle();
    expect(find.text('Dr Test'), findsOneWidget);
    expect(find.text('City Hospital'), findsNothing);

    await tester.ensureVisible(find.text('Symptom sections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Symptom sections'));
    await tester.pumpAndSettle();
    expect(find.text('Triggers'), findsOneWidget);
  });

  testWidgets('WT-LBL-01 an empty tab says so', (tester) async {
    await _pump(tester, FakeLabelsRepository());
    expect(
      find.text('No saved labels yet. They are added when you save a record.'),
      findsOneWidget,
    );
  });

  testWidgets('WT-LBL-02 rename shows the note and updates the list', (
    tester,
  ) async {
    final repo = FakeLabelsRepository([
      _l('1', LabelType.hospital, 'City Hospital'),
      _l('2', LabelType.hospital, 'Other Clinic'),
    ]);
    await _pump(tester, repo);
    await tester.tap(find.byTooltip('Rename').first);
    await _openDialog(tester);
    expect(find.text('Rename label'), findsOneWidget);
    // The note is in the dialog as well as at the top of the screen.
    expect(
      find.text('Changing a label does not change records you already saved.'),
      findsNWidgets(2),
    );

    // A name that is used already is refused and the dialog stays.
    await tester.enterText(find.byType(TextField), 'other clinic');
    await tester.tap(find.text('Save'));
    await _openDialog(tester);
    expect(find.text('A label with this name already exists.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'City General');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('City General'), findsOneWidget);
    expect(find.text('City Hospital'), findsNothing);
    expect(repo.labels.map((l) => l.value), contains('City General'));
  });

  testWidgets('WT-LBL-02 cancelling the rename changes nothing', (
    tester,
  ) async {
    final repo = FakeLabelsRepository([
      _l('1', LabelType.hospital, 'City Hospital'),
    ]);
    await _pump(tester, repo);
    await tester.tap(find.byTooltip('Rename'));
    await _openDialog(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('City Hospital'), findsOneWidget);
  });

  testWidgets('WT-LBL-03 delete asks first and removes the label', (
    tester,
  ) async {
    final repo = FakeLabelsRepository([
      _l('1', LabelType.hospital, 'City Hospital'),
      _l('2', LabelType.hospital, 'Other Clinic'),
    ]);
    await _pump(tester, repo);
    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Delete this label? Records you already saved are not changed.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.labels, hasLength(2));

    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(repo.labels.map((l) => l.value), ['Other Clinic']);
    expect(find.text('City Hospital'), findsNothing);
  });

  testWidgets('WT-A11Y-LBL at 200 % text: no overflow, tap targets, labels, '
      'contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      FakeLabelsRepository([
        _l('a', LabelType.hospital, 'Blood report'),
        _l('b', LabelType.hospital, 'Prescription'),
      ]),
    );
    await expectAccessible(tester);
  });
}
