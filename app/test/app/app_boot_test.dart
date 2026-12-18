import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/errors/app_error.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/onboarding_overrides.dart';

class _FakeDb extends Fake implements AppDatabase {}

Future<void> _pump(WidgetTester tester, BootResult boot) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        bootResultProvider.overrideWithValue(boot),
        ...onboardedOverrides(),
      ],
      child: App(boot: boot),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('WT-01 app boots to the placeholder', (tester) async {
    await _pump(tester, BootReady(_FakeDb()));
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('E-DB-101 shows the fatal screen with its title and code', (
    tester,
  ) async {
    await _pump(tester, const BootFatal(AppError.cipherMissing()));
    expect(
      find.text('Encryption is unavailable on this build'),
      findsOneWidget,
    );
    expect(find.text('E-DB-101'), findsOneWidget);
    expect(find.text('Locked'), findsNothing);
  });

  testWidgets('another fatal error shows only its code', (tester) async {
    await _pump(tester, const BootFatal(AppError.keyWriteFailed()));
    expect(find.text('E-KEY-202'), findsOneWidget);
    expect(find.text('Encryption is unavailable on this build'), findsNothing);
  });
}
