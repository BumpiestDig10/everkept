import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/core/ui/attachment_strip.dart';
import 'package:health_journal/features/activities/ui/activity_detail_screen.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/attachments/ui/attachment_viewer_screen.dart';
import 'package:health_journal/features/attachments/ui/attachments_editor_controller.dart';
import 'package:health_journal/features/attachments/ui/record_attachments_editor.dart';
import 'package:health_journal/features/doctor_visits/ui/visit_detail_screen.dart';
import 'package:health_journal/features/food/ui/food_detail_screen.dart';
import 'package:health_journal/features/medicines/ui/dose_detail_screen.dart';
import 'package:health_journal/features/medicines/ui/medicine_detail_screen.dart';
import 'package:health_journal/features/symptoms/ui/symptom_detail_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

import '../../core/db/test_db.dart';
import '../../helpers/wait_until.dart';
import '../backup/backup_fixtures.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

const String _text = 'Attachment not available';

void main() {
  late TestDb t;

  setUp(() async {
    tz_data.initializeTimeZones();
    t = await TestDb.create();
  });
  tearDown(() => t.dispose());

  Future<GoRouter> pump(
    WidgetTester tester,
    Widget Function() home, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 3200);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (context, state) => home()),
        GoRoute(
          path: '/attachments/:id',
          builder: (context, state) =>
              AttachmentViewerScreen(attachmentId: state.pathParameters['id']!),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(t.db),
          clockProvider.overrideWithValue(
            FakeClock(DateTime.utc(2026, 11, 28, 10)),
          ),
          displayZoneProvider.overrideWith(_FixedZone.new),
        ],
        child: MaterialApp.router(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    return router;
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(seconds: 1));
  }

  /// A PDF whose data is missing: before, its tile looked like any PDF.
  Future<void> seed(String table, String ownerType) async {
    await addProfileRow(t.db, 'p1');
    await t.db.settingsDao.set('active_profile_id', 'p1');
    await addRow(t.db, table, 'r1');
    await addAttachment(t.db, 'gone', ownerType, 'r1', dataMissing: 1);
    await t.db.customStatement(
      "UPDATE attachments SET mime_type = 'application/pdf'",
    );
  }

  final screens = <(String, String, Widget Function())>[
    (
      'doctor_visits',
      'doctor_visit',
      () => const VisitDetailScreen(visitId: 'r1'),
    ),
    (
      'medicines',
      'medicine',
      () => const MedicineDetailScreen(medicineId: 'r1'),
    ),
    (
      'medicine_doses',
      'medicine_dose',
      () => const DoseDetailScreen(doseId: 'r1'),
    ),
    ('food_entries', 'food_entry', () => const FoodDetailScreen(foodId: 'r1')),
    (
      'activities',
      'activity',
      () => const ActivityDetailScreen(activityId: 'r1'),
    ),
    ('symptoms', 'symptom', () => const SymptomDetailScreen(symptomId: 'r1')),
  ];

  for (final (table, ownerType, screen) in screens) {
    testWidgets('WT-ATT-10 the $ownerType detail shows "$_text" and opens '
        'the viewer', (tester) async {
      await tester.runAsync(() => seed(table, ownerType));
      await pump(tester, screen, textScale: 2);
      await pumpUntil(tester, find.text(_text));
      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text(_text));
      await tester.pump();
      await tester.tap(find.text(_text));
      await tester.pump();
      await pumpUntil(tester, find.byType(AttachmentViewerScreen));
      await pumpUntil(
        tester,
        find.descendant(
          of: find.byType(AttachmentViewerScreen),
          matching: find.text(_text),
        ),
      );
      await finish(tester);
    });
  }

  testWidgets('WT-ATT-10 the form strip shows "$_text", not the PDF or image '
      'icon', (tester) async {
    RecordAttachment saved(String id, String mime, {required bool missing}) =>
        RecordAttachment(
          id: id,
          fileName: '$id.file',
          label: AttachmentLabel.other,
          mimeType: mime,
          sizeBytes: 3,
          dataMissing: missing,
        );
    final controller = AttachmentsEditorController([
      saved('pdf', 'application/pdf', missing: true),
      saved('photo', 'image/jpeg', missing: true),
    ]);
    addTearDown(controller.dispose);
    final opened = <String>[];
    await pump(
      tester,
      () => Scaffold(
        body: RecordAttachmentsEditor(
          controller: controller,
          ownerType: 'food_entry',
        ),
      ),
      textScale: 2,
    );
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNWidgets(2));
    expect(find.byIcon(Icons.picture_as_pdf_outlined), findsNothing);
    expect(find.byIcon(Icons.image_outlined), findsNothing);
    expect(tester.takeException(), isNull);
    await finish(tester);

    // The tap still reaches the form, which opens the viewer.
    await pump(
      tester,
      () => Scaffold(
        body: AttachmentStrip(
          items: const [
            AttachmentStripItem(
              id: 'pdf',
              fileName: 'a.pdf',
              isPdf: true,
              dataMissing: true,
            ),
          ],
          onAdd: (_) {},
          onOpen: (item) => opened.add(item.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_text));
    expect(opened, ['pdf']);
    await finish(tester);
  });
}
