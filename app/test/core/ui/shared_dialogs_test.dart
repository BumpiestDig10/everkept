import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/ui/confirm_delete_dialog.dart';
import 'package:health_journal/core/ui/unsaved_changes_guard.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// A first page with a button that opens [second].
Widget _twoPages(Widget second) => _app(
  Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => second)),
          child: const Text('open'),
        ),
      ),
    ),
  ),
);

/// A page with a button that shows the delete dialog and stores its answer.
Widget _dialogPage(void Function(bool) onResult, {String? message}) => _app(
  Builder(
    builder: (context) => Scaffold(
      body: TextButton(
        onPressed: () async =>
            onResult(await ConfirmDeleteDialog.show(context, message: message)),
        child: const Text('go'),
      ),
    ),
  ),
);

void main() {
  group('WT-UI-01 UnsavedChangesGuard', () {
    Widget form(bool changed) => UnsavedChangesGuard(
      hasChanges: changed,
      child: const Scaffold(body: Text('the form')),
    );

    testWidgets('WT-UI-01 back with changes asks, Keep editing stays', (
      tester,
    ) async {
      await tester.pumpWidget(_twoPages(form(true)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('the form'), findsOneWidget);
      expect(find.text('Discard changes?'), findsNothing);
    });

    testWidgets('WT-UI-01 Discard leaves the form', (tester) async {
      await tester.pumpWidget(_twoPages(form(true)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('the form'), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('WT-UI-01 back without changes leaves at once', (tester) async {
      await tester.pumpWidget(_twoPages(form(false)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsNothing);
      expect(find.text('the form'), findsNothing);
    });
  });

  group('WT-UI-02 ConfirmDeleteDialog', () {
    testWidgets('WT-UI-02 text and buttons, Delete confirms', (tester) async {
      bool? result;
      await tester.pumpWidget(_dialogPage((value) => result = value));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(
        find.text('Move to Recently deleted? You can restore it for 7 days.'),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);
      final delete = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Delete'),
      );
      final errorColor = Theme.of(tester.element(find.text('Delete')))
          .colorScheme
          .error;
      expect(delete.style?.foregroundColor?.resolve({}), errorColor);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('WT-UI-02 Cancel returns false; custom message works', (
      tester,
    ) async {
      bool? result;
      await tester.pumpWidget(
        _dialogPage((value) => result = value, message: 'Erase for good?'),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Erase for good?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
      expect(find.byType(ConfirmDeleteDialog), findsNothing);
    });
  });
}
