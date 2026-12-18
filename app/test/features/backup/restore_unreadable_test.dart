import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/errors/app_error.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/backup/domain/backup_error.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';
import 'package:health_journal/features/backup/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

import '../../helpers/fake_platform.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/onboarding_overrides.dart';
import '../../helpers/wait_until.dart';
import 'duplicate_detector_test.dart' show journal, person;
import 'restore_fixtures.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

class _Vault extends Fake implements MasterKeyVault {
  int wipes = 0;
  bool failWipe = false;

  @override
  Future<void> wipe() async {
    wipes++;
    if (failWipe) throw const AppError.keyWriteFailed();
  }

  @override
  Future<VaultStatus> state() async =>
      const VaultStatus(VaultState.uninitialised);

  @override
  Future<Uint8List> createInitial() async =>
      Uint8List.fromList(List<int>.filled(32, 1));
}

void main() {
  late _Vault vault;
  late FakeGateway gateway;
  late Directory dir;

  setUp(() {
    tz_data.initializeTimeZones();
    vault = _Vault();
    gateway = FakeGateway(
      backup: journal({
        BackupTable.profiles: [person('p1')],
      }),
    );
    dir = Directory.systemTemp.createTempSync('hj_key_restore');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  /// The app as it starts with E-KEY-201, then [Restore from a backup file].
  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const boot = BootFatal(AppError.keyUnreadable());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          ...onboardedOverrides(),
          masterKeyVaultProvider.overrideWithValue(vault),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(
              store: MemoryStore(),
              clock: FakeClock(DateTime.utc(2026, 11, 28)),
            ),
          ),
          tempFilesProvider.overrideWithValue(
            TempFiles(Directory('${dir.path}/tmp')),
          ),
          databaseFileProvider.overrideWithValue(
            () async => File('${dir.path}/db/journal.db'),
          ),
          databaseOpenerProvider.overrideWithValue(
            (file, key) async => _FakeDb(),
          ),
          smallPrefsProvider.overrideWithValue(FakePrefs()),
          secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
          restoreGatewayProvider.overrideWithValue(gateway),
        ],
        child: const App(boot: boot),
      ),
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Restore from a backup file');
  }

  Future<void> typeReplace(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'REPLACE');
    await tester.pump();
    await tester.tap(find.text('Replace everything'));
    await tester.pump();
  }

  testWidgets('WT-BAK-07 nothing is wiped until REPLACE is typed; then wipe, '
      'then import', (tester) async {
    await open(tester);
    gateway.readError = const BackupError.damaged();
    await pickAndOpen(tester);
    expect(find.text('Wrong password or damaged file'), findsOneWidget);
    gateway.readError = null;
    await enterPassword(tester, goodPassword);
    // Only Replace is offered, and the picked file must outlive the wipe.
    expect(find.text('Merge'), findsNothing);
    expect(gateway.survivesWipe, [true]);
    expect(vault.wipes, 0);
    await tapText(tester, 'Replace');
    await tester.enterText(find.byType(TextField), 'replace');
    await tester.pump();
    expect(vault.wipes, 0);

    // Too little space stops it before anything is wiped.
    gateway.spaceError = const BackupError(BackupErrorKind.noSpace);
    await typeReplace(tester);
    await pumpUntil(
      tester,
      find.text('Not enough storage space. Nothing was changed.'),
    );
    expect(vault.wipes, 0);
    expect(gateway.replaced, 0);

    gateway.spaceError = null;
    var wipedBefore = 0;
    gateway.onReplace = () => wipedBefore = vault.wipes;
    await typeReplace(tester);
    await pumpUntil(tester, find.text('Done'));
    expect(vault.wipes, 1);
    expect(wipedBefore, 1);
    expect(gateway.replaced, 1);
    expect(gateway.log, ['space', 'space', 'replace']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('WT-BAK-07 a failing wipe goes to /wipe', (tester) async {
    vault.failWipe = true;
    await open(tester);
    await pickAndOpen(tester);
    await tapText(tester, 'Replace');
    await typeReplace(tester);
    await pumpUntil(tester, find.text('Type ERASE to confirm'));
    expect(gateway.replaced, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
