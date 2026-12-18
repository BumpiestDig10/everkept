import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/domain/backup_error.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';
import 'package:health_journal/features/backup/domain/import_plan.dart';
import 'package:material_ui/material_ui.dart';

import 'duplicate_detector_test.dart' show food, journal, person;
import 'restore_fixtures.dart';

import '../../helpers/a11y_checks.dart';

const _foods = BackupTable.foodEntries;

/// A phone and a backup of one profile; each name in [pairs] is a food entry
/// that was edited since the backup.
FakeGateway gateway({List<String> pairs = const [], bool extra = false}) =>
    FakeGateway(
      backup: journal({
        BackupTable.profiles: [person('p1')],
        _foods: [
          for (final id in pairs) food(id, description: id),
          if (extra) food('new', description: 'Coffee', minute: 600),
        ],
      }),
      phone: {
        BackupTable.profiles: [person('p1')],
        _foods: [
          for (final id in pairs) food(id, description: id, notes: 'mine $id'),
        ],
      },
    );

void main() {
  testWidgets('WT-BAK-03 a wrong password or a damaged file can be tried '
      'again', (tester) async {
    final fake = gateway(extra: true);
    await openRestore(tester, fake);
    await pickAndOpen(tester, 'wrong one');
    expect(find.text('Wrong password or damaged file'), findsOneWidget);
    await enterPassword(tester, 'still wrong');
    expect(find.text('Wrong password or damaged file'), findsOneWidget);
    for (final (error, message) in [
      (
        const BackupError(BackupErrorKind.incomplete),
        'The backup file is incomplete',
      ),
      (
        const BackupError.newerVersion(),
        'This backup was made by a newer version of the app. Please update '
            'the app first.',
      ),
    ]) {
      fake.readError = error;
      await enterPassword(tester, goodPassword);
      expect(find.text(message), findsOneWidget);
    }
    fake.readError = null;
    await enterPassword(tester, goodPassword);
    expect(find.textContaining('Backup made on'), findsOneWidget);
    expect(find.text('1 profile'), findsOneWidget);
    expect(find.text('Test Person'), findsOneWidget);
    expect(find.text('1 food or drink entry'), findsOneWidget);
    expect(find.text('0 symptoms'), findsOneWidget);
    expect(find.text('Attachments are included'), findsOneWidget);
    // Leaving the restore deletes the picked copy.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(fake.discarded, ['picked1']);
    expect(fake.survivesWipe, [false]);
  });

  testWidgets('WT-BAK-04 Replace needs REPLACE typed; Merge says what it '
      'adds', (tester) async {
    final fake = gateway(extra: true);
    await openRestore(tester, fake);
    await pickAndOpen(tester);
    await tapText(tester, 'Replace');
    expect(
      find.text('Everything on this phone will be replaced by the backup.'),
      findsOneWidget,
    );
    FilledButton button() => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Replace everything'),
    );
    for (final word in ['', 'replace', 'REPLACE ', 'REPLAC']) {
      await tester.enterText(find.byType(TextField), word);
      await tester.pump();
      expect(button().onPressed, isNull, reason: word);
    }
    await tapText(tester, 'Cancel');
    expect(fake.replaced, 0);

    await tapText(tester, 'Merge');
    expect(
      find.text('No duplicates found. 1 item will be added.'),
      findsOneWidget,
    );
    expect(fake.merged, isEmpty);
    await tapText(tester, 'Merge');
    expect(fake.merged, hasLength(1));
    expect(find.text('Added 3 · Replaced 1 · Skipped 2'), findsOneWidget);
    expect(find.text('Attachments added: 4'), findsOneWidget);
    await tapText(tester, 'Done');
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('WT-BAK-04 a confirmed Replace; a failure keeps the screen', (
    tester,
  ) async {
    final fake = gateway(extra: true)
      ..importError = const BackupError(BackupErrorKind.noSpace);
    await openRestore(tester, fake);
    await pickAndOpen(tester);
    await tapText(tester, 'Replace');
    await tester.enterText(find.byType(TextField), 'REPLACE');
    await tester.pump();
    await tapText(tester, 'Replace everything');
    expect(
      find.text('Not enough storage space. Nothing was changed.'),
      findsOneWidget,
    );
    fake.importError = StateError('x');
    await tester.enterText(find.byType(TextField), 'REPLACE');
    await tester.pump();
    await tapText(tester, 'Replace everything');
    expect(
      find.text('Something went wrong. Your data was not changed.\nE-GEN-901'),
      findsOneWidget,
    );
    fake.importError = null;
    await tester.enterText(find.byType(TextField), 'REPLACE');
    await tester.pump();
    await tapText(tester, 'Replace everything');
    expect(fake.replaced, 1);
    expect(find.text('Added 3 · Replaced 1 · Skipped 2'), findsOneWidget);
  });

  testWidgets('WT-BAK-05 duplicates: keep all, or review with bulk choices', (
    tester,
  ) async {
    final all = gateway(pairs: ['Tea', 'Milk', 'Juice']);
    await openRestore(tester, all);
    await pickAndOpen(tester);
    await tapText(tester, 'Merge');
    expect(find.text('3 possible duplicates found.'), findsOneWidget);
    await tapText(tester, 'Keep all (both copies)');
    expect(all.merged.single.records.values, [
      PairResolution.keepBoth,
      PairResolution.keepBoth,
      PairResolution.keepBoth,
    ]);
    await tester.pumpWidget(const SizedBox());

    final fake = gateway(pairs: ['Tea', 'Milk', 'Juice']);
    await openRestore(tester, fake);
    await pickAndOpen(tester);
    await tapText(tester, 'Merge');
    await tapText(tester, 'Review one by one');
    expect(find.text('Food or drink: Tea'), findsOneWidget);
    expect(find.text('Not decided'), findsNWidgets(3));
    OutlinedButton bulk(String label) => tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, label),
    );
    FilledButton merge() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Merge'));
    expect(bulk('Use phone version').onPressed, isNull);
    expect(merge().onPressed, isNull);

    // All three, then one of them changed.
    await tapText(tester, 'Select all');
    await tapText(tester, 'Use phone version');
    expect(find.text('Phone version'), findsNWidgets(3));
    await tester.tap(find.byType(Checkbox).at(2));
    await tester.pump();
    await tapText(tester, 'Use backup version');
    expect(find.text('Backup version'), findsOneWidget);
    await tester.tap(find.byType(Checkbox).at(3));
    await tester.pump();
    await tapText(tester, 'Keep both');
    expect(find.text('Keep both'), findsNWidgets(2));
    expect(merge().onPressed, isNotNull);
    await tapText(tester, 'Merge');
    expect(fake.merged.single.records, {
      (_foods, 'Juice'): PairResolution.keepPhone,
      (_foods, 'Milk'): PairResolution.keepBackup,
      (_foods, 'Tea'): PairResolution.keepBoth,
    });
    expect(find.text('Added 3 · Replaced 1 · Skipped 2'), findsOneWidget);
  });

  testWidgets('WT-BAK-06 the compare screen: phone on top, differences '
      'highlighted, three buttons', (tester) async {
    final fake = gateway(pairs: ['Tea']);
    await openRestore(tester, fake, textScale: 2);
    await pickAndOpen(tester);
    await tapText(tester, 'Merge');
    await tapText(tester, 'Review one by one');
    await expectAccessible(tester);
    for (final (button, answer) in [
      ('phone', 'Phone version'),
      ('backup', 'Backup version'),
      ('both', 'Keep both'),
    ]) {
      await tapText(tester, 'Food or drink: Tea');
      final top = tester.getTopLeft(find.text('On this phone')).dy;
      final bottom = tester.getTopLeft(find.text('From backup file')).dy;
      expect(top, lessThan(bottom));
      // Only the notes differ: they are on the phone alone.
      expect(find.text('Notes (different)'), findsOneWidget);
      expect(find.text('mine Tea'), findsOneWidget);
      expect(find.text('What'), findsNWidgets(2));
      expect(find.text('Keep this version'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
      final target = switch (button) {
        'phone' => find.text('Keep this version').first,
        'backup' => find.text('Keep this version').last,
        _ => find.widgetWithText(OutlinedButton, 'Keep both'),
      };
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
      // Back on the list, with the answer.
      expect(find.text('Review duplicates'), findsOneWidget);
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Food or drink: Tea'),
          matching: find.text(answer),
        ),
        findsOneWidget,
      );
    }
  });
}
