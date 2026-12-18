import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/data/backup_export_service.dart';
import 'package:health_journal/features/backup/data/backup_output.dart';
import 'package:health_journal/features/backup/domain/backup_error.dart';
import 'package:health_journal/features/backup/domain/backup_rules.dart';
import 'package:health_journal/features/backup/providers.dart';
import 'package:health_journal/features/backup/ui/backup_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';

class _Service implements BackupExportService {
  final List<(String, bool)> created = [];
  final List<String> deleted = [];
  Object? failure;

  @override
  Future<BackupOverview> overview() async => const BackupOverview(
    profiles: 1,
    records: 12,
    attachments: 2,
    jsonBytes: 2000,
    attachmentBytes: 3 * 1024 * 1024,
  );

  @override
  Future<BackupFile> create({
    required String password,
    required bool includeAttachments,
  }) async {
    final error = failure;
    if (error != null) throw error;
    created.add((password, includeAttachments));
    return BackupFile(path: '/tmp/${created.length}', fileName: 'b.everkept');
  }

  @override
  Future<void> delete(BackupFile backup) async => deleted.add(backup.path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Output implements BackupOutput {
  final List<String> calls = [];
  bool saveAnswer = true;
  bool fail = false;

  @override
  Future<bool> save(String path, String fileName) async {
    calls.add('save $path $fileName');
    if (fail) throw Exception('x');
    return saveAnswer;
  }

  @override
  Future<void> share(String path, String fileName) async {
    calls.add('share $path $fileName');
    if (fail) throw Exception('x');
  }
}

void main() {
  late _Service service;
  late _Output output;

  setUp(() {
    service = _Service();
    output = _Output();
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(360, 3200);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backupExportServiceProvider.overrideWithValue(service),
          backupOutputProvider.overrideWithValue(output),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: BackupScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final password = find.byType(TextField).first;
  final confirm = find.byType(TextField).last;

  Future<void> create(WidgetTester tester, String first, String second) async {
    await tester.enterText(password, first);
    await tester.enterText(confirm, second);
    await tester.tap(find.text('Create backup'));
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).controller!.text;

  testWidgets('WT-BAK-01 password rules: 8 code points, entered twice, '
      'nothing trimmed', (tester) async {
    await open(tester);
    expect(
      find.text(
        'If you forget this password the backup cannot be opened. We cannot '
        'recover it.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'If you uninstall the app, your data is erased unless you have a '
        'backup.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Use a strong password. Anyone with the file can try to guess it.',
      ),
      findsOneWidget,
    );
    for (final field in [password, confirm]) {
      final widget = tester.widget<TextField>(field);
      expect(widget.obscureText, isTrue);
      expect(widget.enableIMEPersonalizedLearning, isFalse);
    }
    // Characters are code points: 4 emoji are 8 UTF-16 units but only 4. This
    // is checked on the rule itself: the test engine can't lay out the half of
    // an emoji that a hidden field shows while it is typed.
    expect(
      checkBackupPassword('🙂🙂🙂🙂', '🙂🙂🙂🙂'),
      BackupPasswordProblem.tooShort,
    );
    expect(checkBackupPassword('🙂' * 8, '🙂' * 8), isNull);
    await create(tester, '1234567', '1234567');
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    await create(tester, '12345678', '12345679');
    expect(find.text("The passwords don't match."), findsOneWidget);
    await create(tester, '12345678 ', '12345678');
    expect(find.text("The passwords don't match."), findsOneWidget);
    expect(service.created, isEmpty);

    // Spaces count and stay; there is no maximum.
    final long = ' ${'a' * 200} ';
    await create(tester, long, long);
    expect(service.created, [(long, false)]);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
  });

  testWidgets('WT-BAK-01 one Save or one Share, then the screen starts over', (
    tester,
  ) async {
    await open(tester);
    Future<void> ready() => create(tester, 'password1', 'password1');
    void startedOver() {
      expect(find.text('Share'), findsNothing);
      expect(textOf(tester, password), isEmpty);
      expect(textOf(tester, confirm), isEmpty);
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isFalse,
      );
    }

    await tester.tap(find.text('Include attachments'));
    await ready();
    expect(service.created.single, ('password1', true));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Backup saved.'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(output.calls, ['save /tmp/1 b.everkept']);
    expect(service.deleted, ['/tmp/1']);
    startedOver();

    // A cancelled save and a share show nothing.
    output.saveAnswer = false;
    for (final button in ['Save', 'Share']) {
      await ready();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      startedOver();
    }
    expect(service.deleted, ['/tmp/1', '/tmp/2', '/tmp/3']);

    // A failure says so, and the file is deleted all the same.
    output.fail = true;
    for (final (button, message) in [
      ('Save', "Couldn't save the file."),
      ('Share', "Couldn't share the file."),
    ]) {
      await ready();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      startedOver();
      ScaffoldMessenger.of(tester.element(find.byType(BackupScreen)))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
    }
    expect(service.deleted.length, 5);

    // Leaving the screen deletes a file that was not handed over.
    await ready();
    await tester.pumpWidget(const SizedBox());
    expect(service.deleted.length, 6);
  });

  testWidgets('WT-BAK-01 a failed backup shows its message', (tester) async {
    await open(tester);
    service.failure = const BackupError(BackupErrorKind.noSpace);
    await create(tester, 'password1', 'password1');
    expect(
      find.text('Not enough storage space. Nothing was changed.'),
      findsOneWidget,
    );
    service.failure = StateError('x');
    await create(tester, 'password1', 'password1');
    expect(
      find.text('Something went wrong. Your data was not changed.\nE-GEN-901'),
      findsOneWidget,
    );
    expect(find.text('Share'), findsNothing);
  });

  testWidgets('WT-BAK-02 counts and both sizes are shown, also at 200 % text', (
    tester,
  ) async {
    await open(tester, textScale: 2);
    await expectAccessible(tester);
    for (final line in [
      '1 profile',
      '12 records',
      '2 attachments',
      'Size without attachments: about 2 KB',
      'Size with attachments: about 3.1 MB',
    ]) {
      expect(find.text(line), findsOneWidget, reason: line);
    }
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });
}
