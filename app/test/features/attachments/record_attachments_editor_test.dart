import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/attachments/data/attachment_service.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/attachments/ui/attachments_editor_controller.dart';
import 'package:health_journal/features/attachments/ui/record_attachments_editor.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'attachment_test_support.dart';

Future<(AttachmentsEditorController, FakeAttachmentPicker)> _pump(
  WidgetTester tester, {
  required String ownerType,
  bool? includeScanMedicine,
}) async {
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final picker = FakeAttachmentPicker();
  final controller = AttachmentsEditorController(const []);
  addTearDown(controller.dispose);
  final service = AttachmentService(
    picker: picker,
    guard: ExternalActivityGuard(),
    clock: FakeClock(DateTime.utc(2026, 11, 17, 4, 30)),
    runner: inlineRunner,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [attachmentServiceProvider.overrideWithValue(service)],
      child: MaterialApp.router(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => Scaffold(
                body: SingleChildScrollView(
                  child: includeScanMedicine == null
                      ? RecordAttachmentsEditor(
                          controller: controller,
                          ownerType: ownerType,
                        )
                      : RecordAttachmentsEditor(
                          controller: controller,
                          ownerType: ownerType,
                          includeScanMedicine: includeScanMedicine,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (controller, picker);
}

void main() {
  group('WT-ATT-08 Scan medicine in the shared editor (Q-41)', () {
    testWidgets('by default the add menu has no "Scan medicine"', (
      tester,
    ) async {
      await _pump(tester, ownerType: 'doctor_visit');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Take photo'), findsOneWidget);
      expect(find.text('Scan medicine'), findsNothing);
    });

    testWidgets('includeScanMedicine: false shows no "Scan medicine" either', (
      tester,
    ) async {
      await _pump(tester, ownerType: 'medicine', includeScanMedicine: false);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Scan medicine'), findsNothing);
    });

    testWidgets('includeScanMedicine: true shows it, and the photo taken '
        'with it gets the label Medicine strip', (tester) async {
      final (controller, picker) = await _pump(
        tester,
        ownerType: 'medicine',
        includeScanMedicine: true,
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Scan medicine'), findsOneWidget);

      picker.next = FakePickedSource('strip.jpg', jpegBytes(64, 48));
      await tester.tap(find.text('Scan medicine'));
      await tester.pumpAndSettle();
      expect(picker.calls, ['camera']);
      expect(controller.items.single.label, AttachmentLabel.medicineStrip);
    });

    testWidgets('Take photo on the same form still gets the label Other', (
      tester,
    ) async {
      final (controller, picker) = await _pump(
        tester,
        ownerType: 'medicine',
        includeScanMedicine: true,
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      picker.next = FakePickedSource('a.jpg', jpegBytes(64, 48));
      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();
      expect(controller.items.single.label, AttachmentLabel.other);
    });
  });
}
