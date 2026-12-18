import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/errors/app_error.dart';
import 'package:health_journal/core/security/app_lock_state.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/lock/ui/unlock_panel.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/memory_store.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Future<UnlockResult> Function() onFingerprint,
  ) async {
    final clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(clock),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(store: MemoryStore(), clock: clock),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: UnlockPanel(
                onPin: (_) async => const UnlockResult(UnlockOutcome.success),
                onFingerprint: onFingerprint,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final button = find.widgetWithText(TextButton, 'Use fingerprint');

  bool enabled(WidgetTester tester) =>
      tester.widget<TextButton>(button).onPressed != null;

  testWidgets('REG-MT-LOCK-04-1 cancel: button and keypad work again', (
    tester,
  ) async {
    final completer = Completer<UnlockResult>();
    await pump(tester, () => completer.future);
    await tester.tap(button);
    await tester.pump();
    expect(enabled(tester), isFalse); // busy while the prompt is open
    completer.complete(const UnlockResult(UnlockOutcome.cancelled));
    await tester.pumpAndSettle();
    expect(enabled(tester), isTrue);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '1'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('REG-MT-LOCK-04-2 an escaped error never leaves it busy', (
    tester,
  ) async {
    await pump(tester, () async => throw const AppError.keyWriteFailed());
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(enabled(tester), isTrue);
  });

  testWidgets('REG-MT-LOCK-04-3 a non-AppError throw never leaves it busy', (
    tester,
  ) async {
    await pump(tester, () async => throw StateError('plugin'));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(enabled(tester), isTrue);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '1'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('WT-LOCK-15 after every failed fingerprint the PIN pad works', (
    tester,
  ) async {
    final outcomes = [
      UnlockOutcome.cancelled,
      UnlockOutcome.unavailable,
      UnlockOutcome.unavailable, // the controller maps `unsupported` to this
    ];
    var pinUnlocks = 0;
    final clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(clock),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(store: MemoryStore(), clock: clock),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: UnlockPanel(
                onPin: (_) async {
                  pinUnlocks++;
                  return const UnlockResult(UnlockOutcome.success);
                },
                onFingerprint: () async => UnlockResult(outcomes.removeAt(0)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(enabled(tester), isTrue);
    }
    for (final d in ['1', '2', '3', '4']) {
      await tester.tap(find.widgetWithText(FilledButton, d));
      await tester.pump();
    }
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(pinUnlocks, 1);
  });
}
