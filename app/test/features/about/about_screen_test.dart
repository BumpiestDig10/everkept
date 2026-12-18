import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/app_info.dart';
import 'package:health_journal/features/about/ui/about_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';

void main() {
  testWidgets('WT-ABOUT-01 About shows the version, disclaimer and limits', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: AboutScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // WT-ABOUT-02 (tagline part, owner Q-104): the name and "Personal Log".
    expect(find.text('Everkept'), findsOneWidget);
    expect(find.text('Personal Log'), findsOneWidget);

    // "Version 0.90.0 (build 1)", from the same constants as appVersion.
    final parts = appVersionParts!;
    expect(
      find.text('Version ${parts.name} (build ${parts.number})'),
      findsOneWidget,
    );

    // The disclaimer of PD-27.
    expect(find.text('Disclaimer'), findsOneWidget);
    expect(
      find.text(
        'Everkept is a personal diary. It does not give medical advice. '
        'Everything you enter stays on this phone.',
      ),
      findsOneWidget,
    );

    // The limitations of 06_SECURITY.md §12, and the notes the edge cases ask
    // for (EC-ATT-08, EC-BIN-03, EC-DEV-05, EC-EXP-06).
    expect(find.text('Privacy & limitations'), findsOneWidget);
    for (final fragment in [
      'screen PIN and can add a fingerprint',
      'With the app lock off, anyone holding the unlocked phone',
      'Exported PDFs and shared files are outside',
      'Android stores the notification text without encryption',
      'Screen readers and accessibility services',
      'Some camera apps keep their own copy',
      "by the phone's clock",
      'If you uninstall the app, Android deletes all its data',
    ]) {
      await tester.scrollUntilVisible(
        find.textContaining(fragment),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining(fragment), findsOneWidget, reason: fragment);
    }
  });

  testWidgets('WT-ABOUT-01 the licences button opens the licence page', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: AboutScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Open-source licences'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Open-source licences'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('WT-A11Y-ABOUT at 200 % text: no overflow, tap targets, labels, '
      'contrast', (tester) async {
    useTextScale200(tester);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: AboutScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await expectAccessible(tester);
  });
}
