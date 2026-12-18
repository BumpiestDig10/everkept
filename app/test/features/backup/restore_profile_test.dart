import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/domain/backup_data.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';
import 'package:health_journal/features/backup/domain/import_plan.dart';
import 'package:material_ui/material_ui.dart';

import 'duplicate_detector_test.dart' show journal, person;
import 'restore_fixtures.dart';

const _profiles = BackupTable.profiles;

FakeGateway gateway(
  List<BackupRow> phone,
  List<BackupRow> backup, {
  Set<String> binned = const {},
}) => FakeGateway(
  backup: journal({_profiles: backup}),
  phone: {_profiles: phone},
  binned: {_profiles: binned},
);

Future<void> merge(WidgetTester tester, FakeGateway fake) async {
  await openRestore(tester, fake);
  await pickAndOpen(tester);
  await tapText(tester, 'Merge');
}

/// Types [name] into the new-name dialog and confirms.
Future<void> useName(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(TextField), name);
  await tapText(tester, 'Use this name');
}

ProfileDecision decisionOf(FakeGateway fake, String id) =>
    fake.merged.single.profiles[id]!;

void main() {
  testWidgets('WT-BAK-08 other details: both versions are labelled and the '
      'differing fields highlighted', (tester) async {
    final fake = gateway(
      [person('p1', notes: 'phone notes')],
      [person('p1', notes: 'backup notes')],
    );
    await merge(tester, fake);
    expect(find.text('On this phone'), findsOneWidget);
    expect(find.text('From backup file'), findsOneWidget);
    expect(find.text('Notes for doctor (different)'), findsNWidgets(2));
    expect(find.text('Name'), findsNWidgets(2));
    expect(find.text('Keep this version'), findsNWidgets(2));

    // [Cancel] imports nothing.
    await tapText(tester, 'Cancel');
    expect(find.textContaining('Backup made on'), findsOneWidget);
    expect(fake.merged, isEmpty);

    // The phone's version.
    await tapText(tester, 'Merge');
    await tapText(tester, 'Keep this version');
    await tapText(tester, 'Merge');
    final kept = decisionOf(fake, 'p1') as MergeProfile;
    expect(kept.useBackupDetails, isFalse);
  });

  testWidgets('WT-BAK-08 the backup\'s version, with a new name when its name '
      'is used', (tester) async {
    final fake = gateway(
      [person('p1', name: 'Renamed'), person('x', name: 'Test Person')],
      [person('p1')],
    );
    await merge(tester, fake);
    await tester.tap(find.text('Keep this version').last);
    await tester.pumpAndSettle();
    expect(
      find.text('The name Test Person is already used. Enter another name.'),
      findsOneWidget,
    );
    await useName(tester, 'Person 2');
    expect(
      find.text('Use 1 to 40 letters, with single spaces between words.'),
      findsOneWidget,
    );
    await useName(tester, 'test  person');
    await useName(tester, 'TEST PERSON');
    expect(find.text('This name is already used.'), findsOneWidget);
    await useName(tester, ' Third Person ');
    await tapText(tester, 'Merge');
    final taken = decisionOf(fake, 'p1') as MergeProfile;
    expect((taken.useBackupDetails, taken.newName), (true, 'Third Person'));
  });

  testWidgets('WT-BAK-08 Keep both with the same names asks a new name for '
      'the chosen profile', (tester) async {
    Future<AddProfile> keepBoth({required bool renamePhone}) async {
      final fake = gateway(
        [person('p1', notes: 'phone notes')],
        [person('p1')],
      );
      await merge(tester, fake);
      await tapText(tester, 'Keep both');
      expect(
        find.text(
          'Both profiles have the same name. Choose which one to rename.',
        ),
        findsOneWidget,
      );
      if (renamePhone) {
        await tapText(tester, 'Rename the profile on this phone');
      }
      await useName(tester, 'Test Person');
      expect(find.text('This name is already used.'), findsOneWidget);
      await useName(tester, 'Old Person');
      await tapText(tester, 'Merge');
      final decision = decisionOf(fake, 'p1') as AddProfile;
      await tester.pumpWidget(const SizedBox());
      return decision;
    }

    final backup = await keepBoth(renamePhone: false);
    expect((backup.newName, backup.phoneNewName), ('Old Person', null));
    final phone = await keepBoth(renamePhone: true);
    expect((phone.newName, phone.phoneNewName), (null, 'Old Person'));
  });

  testWidgets('WT-BAK-08 the same person, or a different one with a new name; '
      'a binned profile id', (tester) async {
    final same = gateway([person('a')], [person('b')]);
    await merge(tester, same);
    await tapText(tester, 'Same person (merge into existing)');
    await tapText(tester, 'Merge');
    expect(decisionOf(same, 'b'), isA<MergeProfile>());
    await tester.pumpWidget(const SizedBox());

    final different = gateway([person('a')], [person('b')]);
    await merge(tester, different);
    await tapText(tester, 'Different person (add as new profile)');
    // Dismissing the name dialog leaves the question open.
    await tester.tap(find.widgetWithText(TextButton, 'Cancel').last);
    await tester.pumpAndSettle();
    expect(find.text('Same person (merge into existing)'), findsOneWidget);
    await tapText(tester, 'Different person (add as new profile)');
    await useName(tester, 'Test Person');
    expect(find.text('This name is already used.'), findsOneWidget);
    await useName(tester, 'Other Person');
    await tapText(tester, 'Merge');
    expect((decisionOf(different, 'b') as AddProfile).newName, 'Other Person');
    await tester.pumpWidget(const SizedBox());

    final binned = gateway(const [], [person('a')], binned: {'a'});
    await merge(tester, binned);
    expect(
      find.text(
        'The profile Test Person from the backup is in Recently deleted on '
        'this phone.',
      ),
      findsOneWidget,
    );
    await tapText(tester, 'Cancel and restore it first');
    expect(binned.merged, isEmpty);
    await tapText(tester, 'Merge');
    await tapText(tester, 'Add as new profile');
    await tapText(tester, 'Merge');
    expect((decisionOf(binned, 'a') as AddProfile).newName, isNull);
  });
}
