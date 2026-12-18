import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/attachments/data/attachment_service.dart';
import 'package:health_journal/features/attachments/data/document_scan_service.dart';
import 'package:health_journal/features/attachments/domain/attachment_error.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/attachments/ui/scan_review_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'attachment_test_support.dart';

import '../../helpers/a11y_checks.dart';

class _Harness {
  _Harness() : picker = FakeAttachmentPicker();

  final FakeAttachmentPicker picker;

  /// What the screen returned when it closed.
  PendingAttachment? result;
  bool closed = false;

  Future<void> pump(WidgetTester tester) async {
    final clock = FakeClock(DateTime(2026, 11, 18, 10, 30));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  result = await context.push<PendingAttachment>(
                    '/attachments/scan',
                  );
                  closed = true;
                },
                child: const Text('scan'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/attachments/scan',
          builder: (context, state) => const ScanReviewScreen(),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          attachmentServiceProvider.overrideWithValue(
            AttachmentService(
              picker: picker,
              guard: ExternalActivityGuard(),
              clock: clock,
              runner: inlineRunner,
            ),
          ),
          documentScanServiceProvider.overrideWithValue(
            DocumentScanService(clock: clock, runner: inlineRunner),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the scan screen; the first photo is [first].
  Future<void> open(WidgetTester tester, {FakePickedSource? first}) async {
    picker.next = first;
    await tester.tap(find.text('scan'));
    await tester.pumpAndSettle();
  }

  /// Presses [Add page] with [photo] as the camera's picture.
  Future<void> addPage(WidgetTester tester, FakePickedSource photo) async {
    picker.next = photo;
    await tester.tap(find.text('Add page'));
    await tester.pumpAndSettle();
  }
}

FakePickedSource _photo(int w, int h) =>
    FakePickedSource('p.jpg', jpegBytes(w, h));

void main() {
  testWidgets('WT-ATT-01 the camera opens first, then pages can be added', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester);
    await h.open(tester, first: _photo(600, 400));
    expect(h.picker.calls, ['camera']);
    expect(find.text('Page 1'), findsOneWidget);
    await h.addPage(tester, _photo(300, 500));
    expect(find.text('Page 2'), findsOneWidget);
    expect(h.picker.calls, ['camera', 'camera']);
  });

  testWidgets('WT-ATT-01 reorder, rotate and delete pages, then save as PDF', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester);
    await h.open(tester, first: _photo(600, 400));
    await h.addPage(tester, _photo(300, 500));
    await h.addPage(tester, _photo(200, 200));
    expect(find.text('Page 3'), findsOneWidget);

    // Remove the third page.
    await tester.tap(find.byTooltip('Remove page 3'));
    await tester.pumpAndSettle();
    expect(find.text('Page 3'), findsNothing);

    // Turn the first page (landscape) clockwise.
    await tester.tap(find.byTooltip('Turn page 1 clockwise'));
    await tester.pumpAndSettle();

    // Drag the second page above the first.
    final gesture = await tester.startGesture(
      tester.getCenter(find.byTooltip('Drag to move page 2')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, -12));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save as PDF'));
    await tester.pumpAndSettle();

    expect(h.closed, isTrue);
    final pdf = h.result!;
    expect(pdf.mimeType, 'application/pdf');
    expect(pdf.pageCount, 2);
    // Page 2 (300 x 500) is first now; the landscape page was turned, so it is
    // 400 x 600 and second.
    expect(scanPdfPageImages(pdf.bytes), [(300, 500), (400, 600)]);
  });

  testWidgets('WT-ATT-01 an empty scan cannot be saved', (tester) async {
    final h = _Harness();
    await h.pump(tester);
    await h.open(tester); // the camera was closed without a photo
    expect(find.textContaining('No pages yet'), findsOneWidget);
    final save = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Save as PDF'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(save.onPressed, isNull);
    // Add page still works.
    await h.addPage(tester, _photo(100, 100));
    expect(find.text('Page 1'), findsOneWidget);
  });

  testWidgets('WT-ATT-01 at most 20 pages', (tester) async {
    final h = _Harness();
    await h.pump(tester);
    await h.open(tester, first: _photo(40, 40));
    for (var i = 1; i < 20; i++) {
      await h.addPage(tester, _photo(40, 40));
    }
    expect(find.text('You can scan up to 20 pages.'), findsOneWidget);
    final add = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Add page'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(add.onPressed, isNull);
  });

  testWidgets('WT-ATT-01 leaving with pages asks "Discard changes?"', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester);
    await h.open(tester, first: _photo(100, 100));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Page 1'), findsOneWidget);
    expect(h.closed, isFalse);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(h.closed, isTrue);
    expect(h.result, isNull);
  });

  testWidgets('WT-ATT-01 a camera that cannot open shows a friendly message', (
    tester,
  ) async {
    final h = _Harness();
    h.picker.error = const AttachmentError(
      AttachmentErrorKind.cameraUnavailable,
    );
    await h.pump(tester);
    await h.open(tester);
    expect(
      find.text(
        'No camera app available. You can still choose a photo or a file.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('No pages yet'), findsOneWidget);
  });

  testWidgets('WT-A11Y-SCAN at 200 % text: the scan review has no overflow, '
      'tap targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    final h = _Harness();
    await h.pump(tester);
    await h.open(tester, first: _photo(600, 400));
    await h.addPage(tester, _photo(300, 500));
    await expectAccessible(tester);
  });
}
