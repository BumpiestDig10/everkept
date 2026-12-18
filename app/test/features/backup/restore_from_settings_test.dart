import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/features/backup/domain/backup_tables.dart';
import 'package:health_journal/features/backup/providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_platform.dart';
import '../../helpers/onboarding_overrides.dart';
import 'duplicate_detector_test.dart' show journal, person;
import 'restore_fixtures.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

void main() {
  for (final lockOn in [false, true]) {
    testWidgets('WT-BAK-09 Restore → Replace from Settings with the lock '
        '${lockOn ? 'on' : 'off'}: the restore screen stays, the backup is '
        'imported, the result shows', (tester) async {
      final gateway = FakeGateway(
        backup: journal({
          BackupTable.profiles: [person('p1')],
        }),
      );
      final boot = BootReady(_FakeDb());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bootResultProvider.overrideWithValue(boot),
            ...onboardedOverrides(),
            restoreGatewayProvider.overrideWithValue(gateway),
            smallPrefsProvider.overrideWithValue(FakePrefs()),
            secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
          ],
          child: App(boot: boot),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NavigationBar)),
      );
      if (lockOn) {
        container
            .read(appLockProvider.notifier)
            .setLockSettings(lockOn: true, biometricAvailable: false);
      }
      // Where Settings → Restore from file goes: a pushed route.
      unawaited(
        GoRouter.of(tester.element(find.byType(NavigationBar)))
            .push('/more/restore'),
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'Choose file');
      await enterPassword(tester, goodPassword);
      await tapText(tester, 'Replace');
      await tester.enterText(find.byType(TextField), 'REPLACE');
      await tester.pump();
      await tapText(tester, 'Replace everything');

      debugPrint(
        'WT-BAK-09 lockOn=$lockOn phase='
        '${container.read(appLockProvider).phase} '
        'replaced=${gateway.replaced} log=${gateway.log} '
        'lockScreen=${find.text('Forgot PIN?').evaluate().isNotEmpty}',
      );
      expect(gateway.replaced, 1);
      expect(container.read(appLockProvider).phase, LockPhase.unlocked);
      expect(find.text('Forgot PIN?'), findsNothing);
      expect(find.text('Added 3 · Replaced 1 · Skipped 2'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
