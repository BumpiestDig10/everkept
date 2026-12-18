import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/features/settings/ui/notification_settings.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('WT-SET-03 "Show details in notifications" is off by default; '
      'turning it on asks first; off needs no question', (tester) async {
    final changes = StreamController<bool>.broadcast(sync: true);
    final saved = <bool>[];
    var on = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          showNotificationDetailsProvider.overrideWith((ref) async* {
            yield on;
            yield* changes.stream;
          }),
          setShowNotificationDetailsProvider.overrideWithValue((value) async {
            saved.add(value);
            on = value;
            changes.add(value);
          }),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: NotificationSettings()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    bool value() =>
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;
    expect(value(), isFalse);

    // Cancel keeps it off.
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(find.text('Show details in notifications?'), findsOneWidget);
    await tester.tap(find.text('Keep them hidden'));
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
    expect(value(), isFalse);

    // Confirm turns it on.
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show details'));
    await tester.pumpAndSettle();
    expect(saved, [true]);
    expect(value(), isTrue);

    // Off again asks nothing.
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(saved, [true, false]);
    expect(value(), isFalse);
    await changes.close();
  });
}
