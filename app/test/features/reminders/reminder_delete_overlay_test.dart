import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/reminders/providers.dart';
import 'package:health_journal/features/reminders/ui/reminder_form_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/fake_reminders_repository.dart';

void main() {
  testWidgets('WT-REM-10 Delete → confirm: a Deleting… overlay covers the '
      'form until the delete ends; then the form closes', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeRemindersRepository()
      ..row = reminderRow(id: 'r9')
      ..holdDelete = Completer<void>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          use24HourProvider.overrideWith((ref) => Stream.value(false)),
          activeProfileIdProvider.overrideWith((ref) => Stream.value('p1')),
          remindersRepositoryProvider.overrideWithValue(repo),
          notificationGatewayProvider.overrideWithValue(
            FakeNotificationGateway(),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          initialRoute: '/screen',
          routes: {
            '/': (_) => const SizedBox(),
            '/screen': (_) => const ReminderFormScreen(reminderId: 'r9'),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Deleting…'), findsNothing);
    await tester.tap(find.text('Delete reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    expect(find.text('Deleting…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(repo.deleted, isEmpty);

    // Back does nothing while it runs.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Deleting…'), findsOneWidget);

    repo.holdDelete!.complete();
    await tester.pumpAndSettle();
    expect(repo.deleted, ['r9']);
    expect(find.text('Deleting…'), findsNothing);
    expect(find.byType(ReminderFormScreen), findsNothing);
  });
}
