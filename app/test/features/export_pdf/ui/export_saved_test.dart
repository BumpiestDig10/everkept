import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/features/export_pdf/data/pdf_output.dart';
import 'package:material_ui/material_ui.dart';

import 'export_screen_harness.dart';

const _saved = 'PDF saved.';

/// A made PDF on screen, then [button] and [Continue].
Future<ExportHarness> _use(
  WidgetTester tester,
  String button, {
  bool saved = false,
  Object? error,
}) async {
  final h = ExportHarness();
  h.output
    ..saved = saved
    ..error = error;
  await h.pump(tester);
  await h.tap(tester, 'Create PDF');
  await h.tap(tester, button);
  await h.tap(tester, 'Continue');
  return h;
}

void main() {
  testWidgets('WT-PDF-09 a successful save shows "PDF saved."; [OK] closes it '
      'and leaves Save and Share', (tester) async {
    final h = await _use(tester, 'Save', saved: true);

    expect(find.text(_saved), findsOneWidget);
    expect(h.store.files, isEmpty);
    await h.tap(tester, 'OK');
    expect(find.text(_saved), findsNothing);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);

    // A later save says it again.
    await h.tap(tester, 'Save');
    await h.tap(tester, 'Continue');
    expect(find.text(_saved), findsOneWidget);
  });

  testWidgets('WT-PDF-09 a cancelled save shows no dialog and no message', (
    tester,
  ) async {
    await _use(tester, 'Save');

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('WT-PDF-09 a failed save shows its message and no dialog', (
    tester,
  ) async {
    await _use(tester, 'Save', saved: true, error: StateError('no'));

    expect(find.text("Couldn't save the file."), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('WT-PDF-09 a successful share shows nothing', (tester) async {
    await _use(tester, 'Share', saved: true);

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('WT-PDF-09 the plugin save dialog: a path is a save, none is a '
      'cancel', (tester) async {
    const channel = MethodChannel('flutter_file_dialog');
    String? answer;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => answer);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final output = PluginPdfOutput(ExternalActivityGuard());

    expect(await output.save('a.pdf', 'b.pdf'), isFalse);
    answer = '/document/b.pdf';
    expect(await output.save('a.pdf', 'b.pdf'), isTrue);
  });
}
