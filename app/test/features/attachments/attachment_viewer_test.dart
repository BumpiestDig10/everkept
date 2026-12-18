import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/attachments/data/pdf_rasterizer.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/attachment_viewer_args.dart';
import 'package:health_journal/features/attachments/domain/attachment_viewer_result.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';
import 'package:health_journal/features/attachments/domain/record_attachment.dart';
import 'package:health_journal/features/attachments/domain/stored_attachment.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/attachments/ui/attachment_viewer_screen.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'attachment_test_support.dart';

import '../../helpers/a11y_checks.dart';

class _FakeRepository implements AttachmentsRepository {
  _FakeRepository(this.files);

  final Map<String, StoredAttachment> files;

  @override
  Future<StoredAttachment?> load(String id) async => files[id];

  @override
  Future<void> savePending(
    String profileId,
    String ownerType,
    String ownerId,
    PendingAttachment pending, {
    int sortOrder = 0,
  }) => throw UnimplementedError();

  @override
  Future<void> applyChanges(
    String profileId,
    String ownerType,
    String ownerId,
    AttachmentChanges changes,
  ) => throw UnimplementedError();

  @override
  Stream<List<RecordAttachment>> watchForOwner(
    String ownerType,
    String ownerId,
  ) => throw UnimplementedError();
}

class _FakeRasterizer implements PdfRasterizer {
  _FakeRasterizer({this.pageCount = 3, this.fail = false});

  final int pageCount;
  final bool fail;

  /// The `pages` argument of every call.
  final List<List<int>?> calls = [];

  @override
  Stream<RasterPage> raster(
    Uint8List pdf, {
    List<int>? pages,
    required double dpi,
  }) {
    calls.add(pages);
    if (fail) return Stream.error(Exception('password protected'));
    if (pages == null) {
      return Stream.fromIterable([
        for (var i = 0; i < pageCount; i++)
          RasterPage(33, 47, Uint8List(33 * 47 * 4)),
      ]);
    }
    return Stream.value(RasterPage(10, 14, Uint8List(10 * 14 * 4)));
  }
}

class _Harness {
  Object? result;
  bool closed = false;

  Future<void> pump(
    WidgetTester tester, {
    Map<String, StoredAttachment> files = const {},
    PdfRasterizer? rasterizer,
    PendingAttachment? pending,
    String id = 'a1',
    bool fromForm = true,
    bool settle = true,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  result = await context.push<AttachmentViewerResult>(
                    '/attachments/$id',
                    extra: AttachmentViewerArgs(
                      fromForm: fromForm,
                      pending: pending,
                    ),
                  );
                  closed = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/attachments/:id',
          builder: (context, state) => AttachmentViewerScreen(
            attachmentId: state.pathParameters['id']!,
            args: state.extra is AttachmentViewerArgs
                ? state.extra! as AttachmentViewerArgs
                : const AttachmentViewerArgs(),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (pending == null)
            attachmentsRepositoryProvider.overrideWithValue(
              _FakeRepository(files),
            ),
          if (rasterizer != null)
            pdfRasterizerProvider.overrideWithValue(rasterizer),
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
    await tester.tap(find.text('open'));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      // Spinners of pages that are still loading never stop animating.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
  }
}

StoredAttachment _jpeg({String name = 'Report scan.jpg'}) => StoredAttachment(
  id: 'a1',
  fileName: name,
  mimeType: 'image/jpeg',
  bytes: jpegBytes(80, 60),
);

StoredAttachment _pdf() => StoredAttachment(
  id: 'a1',
  fileName: 'letter.pdf',
  mimeType: 'application/pdf',
  bytes: fakePdf(300),
);

void main() {
  testWidgets('WT-ATT-03 an image opens in a zoomable viewer with its name', (
    tester,
  ) async {
    await _Harness().pump(tester, files: {'a1': _jpeg()});
    expect(find.text('Report scan.jpg'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byTooltip('Rename'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
  });

  testWidgets('WT-ATT-03 rename: the new name shows and goes back to the '
      'caller on Back, nothing is written', (tester) async {
    final h = _Harness();
    await h.pump(tester, files: {'a1': _jpeg()});
    await tester.tap(find.byTooltip('Rename'));
    await tester.pumpAndSettle();
    expect(find.text('Rename attachment'), findsOneWidget);
    // The field starts with the current name.
    expect(find.widgetWithText(TextField, 'Report scan.jpg'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Blood test.jpg');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Blood test.jpg'), findsOneWidget);
    expect(h.closed, isFalse);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(h.closed, isTrue);
    final result = h.result! as AttachmentViewerResult;
    expect(result.newName, 'Blood test.jpg');
    expect(result.deleted, isFalse);
  });

  testWidgets('WT-ATT-03 rename: an empty name cannot be saved, Cancel '
      'keeps the old one, Back without a change returns nothing', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester, files: {'a1': _jpeg()});
    await tester.tap(find.byTooltip('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    final save = tester.widget<TextButton>(
      find.ancestor(of: find.text('Save'), matching: find.byType(TextButton)),
    );
    expect(save.onPressed, isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Report scan.jpg'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(h.closed, isTrue);
    expect(h.result, isNull);
  });

  testWidgets('WT-ATT-03 a name longer than 120 characters is cut', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester, files: {'a1': _jpeg()});
    await tester.tap(find.byTooltip('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'x' * 200);
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final name = (h.result! as AttachmentViewerResult).newName!;
    expect(name.runes.length, lessThanOrEqualTo(120));
  });

  testWidgets('WT-ATT-03 delete asks first, then closes with deleted', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester, files: {'a1': _jpeg()});
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Delete this attachment for good? It is not moved to Recently deleted.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(h.closed, isFalse);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(h.closed, isTrue);
    expect((h.result! as AttachmentViewerResult).deleted, isTrue);
  });

  testWidgets('WT-ATT-03 an attachment that is not saved yet opens from '
      'memory', (tester) async {
    final pending = PendingAttachment(
      id: 'new-1',
      label: AttachmentLabel.other,
      fileName: 'Photo_20261118_1405.jpg',
      mimeType: 'image/jpeg',
      bytes: jpegBytes(40, 30),
      sha256Hex: 'ab',
    );
    await _Harness().pump(tester, pending: pending, id: 'new-1');
    expect(find.text('Photo_20261118_1405.jpg'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('WT-ATT-03 missing data says "Attachment not available"', (
    tester,
  ) async {
    await _Harness().pump(
      tester,
      files: {
        'a1': const StoredAttachment(
          id: 'a1',
          fileName: 'lost.jpg',
          mimeType: 'image/jpeg',
          bytes: null,
        ),
      },
    );
    expect(find.text('Attachment not available'), findsOneWidget);
  });

  testWidgets('WT-ATT-04 an unreadable or protected PDF says "Preview not '
      'available"', (tester) async {
    await _Harness().pump(
      tester,
      files: {'a1': _pdf()},
      rasterizer: _FakeRasterizer(fail: true),
    );
    expect(find.text('Preview not available'), findsOneWidget);
    // The file is still there to rename or delete.
    expect(find.text('letter.pdf'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
  });

  testWidgets('WT-ATT-04 a PDF without any page says "Preview not available"', (
    tester,
  ) async {
    await _Harness().pump(
      tester,
      files: {'a1': _pdf()},
      rasterizer: _FakeRasterizer(pageCount: 0),
    );
    expect(find.text('Preview not available'), findsOneWidget);
  });

  testWidgets('WT-ATT-04 a PDF is shown page by page, only the pages near '
      'the screen are rendered', (tester) async {
    final rasterizer = _FakeRasterizer(pageCount: 40);
    await _Harness().pump(
      tester,
      files: {'a1': _pdf()},
      rasterizer: rasterizer,
      settle: false,
    );
    // One pass over all pages at a tiny size, then single pages on demand.
    expect(rasterizer.calls.first, isNull);
    final single = rasterizer.calls.skip(1).toList();
    expect(single, isNotEmpty);
    expect(single.length, lessThan(40));
    expect(single.every((pages) => pages != null && pages.length == 1), isTrue);
    expect(single.first, [0]);
    expect(find.bySemanticsLabel('Page 1 of 40'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WT-ATT-07 opened from a form the viewer has Rename and Delete', (
    tester,
  ) async {
    await _Harness().pump(tester, files: {'a1': _jpeg()});
    expect(find.byTooltip('Rename'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
  });

  testWidgets('WT-ATT-07 opened from a detail screen it is view-only, and '
      'Back closes it with no result', (tester) async {
    final h = _Harness();
    await h.pump(tester, files: {'a1': _jpeg()}, fromForm: false);
    expect(find.text('Report scan.jpg'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byTooltip('Rename'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(h.closed, isTrue);
    expect(h.result, isNull);
  });

  testWidgets('WT-ATT-07 a PDF opened view-only is view-only too', (
    tester,
  ) async {
    await _Harness().pump(
      tester,
      files: {'a1': _pdf()},
      rasterizer: _FakeRasterizer(fail: true),
      fromForm: false,
    );
    expect(find.text('Preview not available'), findsOneWidget);
    expect(find.byTooltip('Rename'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
  });

  testWidgets('WT-ATT-06 an image whose bytes cannot be decoded says '
      '"Preview not available"', (tester) async {
    await _Harness().pump(
      tester,
      files: {
        'a1': StoredAttachment(
          id: 'a1',
          fileName: 'broken.jpg',
          mimeType: 'image/jpeg',
          bytes: Uint8List.fromList(List.filled(64, 7)),
        ),
      },
      settle: false,
    );
    // The decoder works on the real event loop, not in the test's fake time:
    // let it run in short steps, with a limit, until the message appears.
    final message = find.text('Preview not available');
    for (var i = 0; i < 50 && message.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(message, findsOneWidget);
    // The file is still there, with its name; the failed decode is handled by
    // the image's error builder, so nothing crashes.
    expect(find.text('broken.jpg'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WT-A11Y-VIEW at 200 % text: the viewer has no overflow, tap '
      'targets, labels, contrast', (tester) async {
    useTextScale200(tester);
    await _Harness().pump(tester, files: {'a1': _jpeg()});
    await expectAccessible(tester);
  });
}
