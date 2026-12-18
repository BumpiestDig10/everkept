import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/secure_key_value_store.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/ui/confirm_delete_dialog.dart';
import 'package:health_journal/features/timeline/ui/timeline_screen.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// IT-03 (`10_TEST_PLAN.md`): the full journey on the phone: onboarding, one
/// record of each type, the timeline shows them, edit, delete, restore from
/// the bin. Fake data only. It starts from a clean first launch, so it erases
/// this debug install's data. Run it with the phone unlocked:
/// `flutter test integration_test/it_03_full_journey_test.dart -d <device-id>`.
Future<void> _deleteDatabaseFiles() async {
  final file = await defaultDatabaseFile();
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final part = File('${file.path}$suffix');
    if (part.existsSync()) part.deleteSync();
  }
}

/// Pumps for up to about 15 seconds until [finder] finds something.
Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 150 && finder.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsWidgets);
}

/// The timeline's list.
Finder _timelineList() => find
    .descendant(
      of: find.byType(TimelineScreen),
      matching: find.byType(Scrollable),
    )
    .first;

/// The lines with [text] on the Timeline screen only (Q-65). With
/// [skipOffstage] false, also those below the screen.
Finder _timelineLine(String text, {bool skipOffstage = true}) =>
    find.descendant(
      of: find.byType(TimelineScreen),
      matching: find.textContaining(text, skipOffstage: skipOffstage),
      skipOffstage: skipOffstage,
    );

/// Checks that no line with [text] is left on the timeline, also below the
/// screen. The Timeline screen must be open: inside a screen that isn't,
/// nothing is ever found.
void _expectLineGone(String text) {
  expect(find.byType(TimelineScreen), findsOneWidget);
  expect(_timelineLine(text, skipOffstage: false), findsNothing);
}

/// Waits for the timeline line with [text], which may be below the screen, and
/// scrolls it into view.
Future<void> _showLine(WidgetTester tester, String text) async {
  final line = _timelineLine(text, skipOffstage: false);
  await _until(tester, line);
  await tester.ensureVisible(line.first);
  await tester.pump(const Duration(milliseconds: 600));
}

/// Taps the first widget with [text] and lets the screen change.
Future<void> _tap(WidgetTester tester, String text) async {
  await _until(tester, find.text(text));
  await tester.tap(find.text(text).first);
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _tab(WidgetTester tester, String label) async {
  final tab = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
  await _until(tester, tab);
  await tester.tap(tab);
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pump(const Duration(milliseconds: 600));
}

/// Opens a quick-add form from the Today tab, optionally types [text] into
/// the field called [field], and saves.
Future<void> _addRecord(
  WidgetTester tester,
  String button, {
  String? field,
  String? text,
}) async {
  await _tab(tester, 'Today');
  await _tap(tester, button);
  if (field != null && text != null) {
    await _until(tester, find.widgetWithText(TextField, field));
    await tester.enterText(find.widgetWithText(TextField, field), text);
    await tester.pump(const Duration(milliseconds: 300));
  }
  await _tap(tester, 'Save');
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('IT-03 onboarding, one record of each type, the timeline, edit, '
      'delete, restore', (tester) async {
    final vault = MasterKeyVault(
      vault: PluginKeyValueStore.vault(),
      bio: PluginKeyValueStore.bio(
        promptTitle: 'Test title',
        promptCancel: 'Test cancel',
      ),
    );
    await vault.wipe();
    await _deleteDatabaseFiles();
    final temp = await TempFiles.create();
    final boot = await bootApp(
      vault: vault,
      temp: temp,
      databaseFile: defaultDatabaseFile,
    );
    expect(boot, isA<BootReady>());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          masterKeyVaultProvider.overrideWithValue(vault),
          tempFilesProvider.overrideWithValue(temp),
        ],
        child: App(boot: boot),
      ),
    );

    // Onboarding: disclaimer, first profile, skip the lock.
    await _tap(tester, 'I understand');
    await _until(tester, find.widgetWithText(TextField, 'Name'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Name'),
      'Test Person',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await _tap(tester, 'Continue');
    await _tap(tester, 'Skip for now');
    await _until(tester, find.text('Quick add'));

    // One record of each type, created in this order, nothing but the food's
    // name filled in: each lands in the top block of today, by creation time.
    await _addRecord(tester, 'Visit');
    await _addRecord(tester, 'Medicine dose');
    await _addRecord(tester, 'Food', field: 'What', text: 'Tea');
    await _addRecord(tester, 'Activity');
    await _addRecord(tester, 'Symptom');

    // The timeline shows all five, in the order they were entered.
    await _tab(tester, 'Timeline');
    const lines = [
      'Doctor visit (not specified)',
      'Took medicine (not specified)',
      'Food/drink: Tea',
      'Activity (not specified)',
      'Symptom (not described)',
    ];
    // The lines can reach below the screen, and the list only finds what it
    // shows, so each is scrolled into view (Q-63). Its place in the list is
    // its place on the screen plus how far the list is scrolled.
    await _until(tester, _timelineLine(lines.first));
    final order = <double>[];
    for (final line in lines) {
      final finder = _timelineLine(line);
      await tester.scrollUntilVisible(finder, 100, scrollable: _timelineList());
      await tester.pump(const Duration(milliseconds: 600));
      final scrolled = tester.state<ScrollableState>(_timelineList());
      order.add(tester.getTopLeft(finder.first).dy + scrolled.position.pixels);
    }
    expect(order, [...order]..sort(), reason: 'lines are in entry order');

    // Edit the food entry.
    await _showLine(tester, 'Food/drink: Tea');
    await tester.tap(_timelineLine('Food/drink: Tea').first);
    await tester.pump(const Duration(milliseconds: 800));
    await _tap(tester, 'Edit');
    await _until(tester, find.widgetWithText(TextField, 'What'));
    await tester.enterText(find.widgetWithText(TextField, 'What'), 'Coffee');
    await tester.pump(const Duration(milliseconds: 300));
    await _tap(tester, 'Save');
    await tester.pump(const Duration(seconds: 1));
    await _back(tester);
    await _tab(tester, 'Timeline');
    await _showLine(tester, 'Food/drink: Coffee');
    _expectLineGone('Food/drink: Tea');

    // Delete it: it leaves the timeline.
    await tester.tap(_timelineLine('Food/drink: Coffee').first);
    await tester.pump(const Duration(milliseconds: 800));
    await _tap(tester, 'Delete');
    // The screen's own "Delete" stays behind the dialog, and a tap on it only
    // closes the dialog, so the dialog's is named (Q-65).
    final confirm = find.descendant(
      of: find.byType(ConfirmDeleteDialog),
      matching: find.text('Delete'),
    );
    await _until(tester, confirm);
    await tester.tap(confirm);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(seconds: 1));
    await _tab(tester, 'Timeline');
    await tester.pump(const Duration(seconds: 1));
    _expectLineGone('Food/drink: Coffee');

    // Restore it from Recently deleted: it comes back on the timeline.
    await _tab(tester, 'More');
    await _tap(tester, 'Recently deleted');
    await _tap(tester, 'Restore');
    await tester.pump(const Duration(seconds: 1));
    await _back(tester);
    await _tab(tester, 'Timeline');
    await _showLine(tester, 'Food/drink: Coffee');
  });
}
