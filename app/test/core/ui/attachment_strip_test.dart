import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/ui/attachment_strip.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/a11y_checks.dart';

/// A 1 x 1 PNG, small enough to use as a thumbnail in a widget test.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

const _photo = 'photo.jpg';

Future<List<AttachmentSource>> _pump(
  WidgetTester tester, {
  List<AttachmentStripItem> items = const [],
  bool includeScanMedicine = false,
  int maxItems = 20,
  bool enabled = true,
  bool withRemove = true,
  List<AttachmentStripItem>? opened,
  List<AttachmentStripItem>? removed,
}) async {
  final added = <AttachmentSource>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AttachmentStrip(
          items: items,
          onAdd: added.add,
          onOpen: opened?.add,
          onRemove: withRemove
              ? (removed ?? <AttachmentStripItem>[]).add
              : null,
          includeScanMedicine: includeScanMedicine,
          maxItems: maxItems,
          enabled: enabled,
        ),
      ),
    ),
  );
  return added;
}

void main() {
  labelTests();
  testWidgets('WT-ATT-02 the add menu has four sources, no Scan medicine', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Attachments'), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    for (final text in [
      'Take photo',
      'Choose image',
      'Choose PDF',
      'Scan document',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.text('Scan medicine'), findsNothing);
  });

  testWidgets('WT-ATT-02 the add menu shows Scan medicine only when asked', (
    tester,
  ) async {
    final added = await _pump(tester, includeScanMedicine: true);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Scan medicine'), findsOneWidget);
    await tester.tap(find.text('Scan medicine'));
    await tester.pumpAndSettle();
    expect(added, [AttachmentSource.scanMedicine]);
    // The menu closed.
    expect(find.text('Take photo'), findsNothing);
  });

  testWidgets('WT-ATT-02 every menu entry reports its source', (tester) async {
    final added = await _pump(tester);
    for (final (text, source) in [
      ('Take photo', AttachmentSource.takePhoto),
      ('Choose image', AttachmentSource.chooseImage),
      ('Choose PDF', AttachmentSource.choosePdf),
      ('Scan document', AttachmentSource.scanDocument),
    ]) {
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
      expect(added.last, source);
    }
    expect(added, hasLength(4));
  });

  testWidgets('WT-ATT-02 thumbnails, a PDF tile, open and remove', (
    tester,
  ) async {
    final opened = <AttachmentStripItem>[];
    final removed = <AttachmentStripItem>[];
    final image = AttachmentStripItem(
      id: 'a1',
      fileName: _photo,
      thumbnail: _png,
      caption: 'Report',
    );
    const pdf = AttachmentStripItem(
      id: 'a2',
      fileName: 'letter.pdf',
      isPdf: true,
    );
    await _pump(tester, items: [image, pdf], opened: opened, removed: removed);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
    expect(find.text(_photo), findsOneWidget);
    expect(find.text('letter.pdf'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);

    await tester.tap(find.byType(Image));
    expect(opened.single.id, 'a1');
    await tester.tap(find.byTooltip('Remove letter.pdf'));
    expect(removed.single.id, 'a2');
    expect(find.bySemanticsLabel('Open $_photo'), findsOneWidget);
  });

  testWidgets('WT-ATT-02 no remove buttons without a remove callback', (
    tester,
  ) async {
    await _pump(
      tester,
      items: const [
        AttachmentStripItem(id: 'a', fileName: 'x.pdf', isPdf: true),
      ],
      withRemove: false,
    );
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('WT-ATT-02 at the limit the Add button is off with a hint', (
    tester,
  ) async {
    await _pump(
      tester,
      maxItems: 2,
      items: const [
        AttachmentStripItem(id: 'a', fileName: 'a.pdf', isPdf: true),
        AttachmentStripItem(id: 'b', fileName: 'b.pdf', isPdf: true),
      ],
    );
    expect(
      find.text('You can attach up to 2 files to one record.'),
      findsOneWidget,
    );
    final add = tester.widget<TextButton>(
      find.ancestor(of: find.text('Add'), matching: find.byType(TextButton)),
    );
    expect(add.onPressed, isNull);
  });

  testWidgets('WT-ATT-02 a busy form disables Add and the thumbnails', (
    tester,
  ) async {
    final opened = <AttachmentStripItem>[];
    await _pump(
      tester,
      enabled: false,
      opened: opened,
      items: const [
        AttachmentStripItem(id: 'a', fileName: 'a.pdf', isPdf: true),
      ],
    );
    final add = tester.widget<TextButton>(
      find.ancestor(of: find.text('Add'), matching: find.byType(TextButton)),
    );
    expect(add.onPressed, isNull);
    await tester.tap(find.byIcon(Icons.picture_as_pdf_outlined));
    expect(opened, isEmpty);
  });

  testWidgets('WT-ATT-02 usable at 200 % text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(
      tester,
      items: [
        AttachmentStripItem(
          id: 'a',
          fileName: 'a-very-long-file-name-for-a-report.pdf',
          thumbnail: _png,
          caption: 'Prescription',
        ),
      ],
    );
    await expectAccessible(tester);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Choose PDF'), findsOneWidget);
  });
}

const _choices = [
  AttachmentLabelChoice(id: 'report', text: 'Report'),
  AttachmentLabelChoice(id: 'prescription', text: 'Prescription'),
  AttachmentLabelChoice(id: 'other', text: 'Other'),
];

Future<List<(String, String)>> _pumpWithLabels(
  WidgetTester tester, {
  List<AttachmentLabelChoice> choices = _choices,
  bool enabled = true,
  String? labelId = 'other',
}) async {
  final picked = <(String, String)>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AttachmentStrip(
          items: [
            AttachmentStripItem(
              id: 'a1',
              fileName: 'scan.pdf',
              isPdf: true,
              labelId: labelId,
            ),
          ],
          onAdd: (_) {},
          labelChoices: choices,
          onLabelChanged: (item, id) => picked.add((item.id, id)),
          enabled: enabled,
        ),
      ),
    ),
  );
  return picked;
}

/// The label button tests (WT-ATT-05).
void labelTests() {
  testWidgets('WT-ATT-05 with several choices a thumbnail shows its label as '
      'a button', (tester) async {
    await _pumpWithLabels(tester);
    expect(find.text('Other'), findsOneWidget);
    expect(find.bySemanticsLabel('Label: Other'), findsOneWidget);
  });

  testWidgets('WT-ATT-05 the menu lists the choices in order, the current one '
      'marked, and a pick reports it', (tester) async {
    final picked = await _pumpWithLabels(tester);
    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();
    final texts = ['Report', 'Prescription', 'Other'];
    final tops = [
      for (final t in texts)
        tester
            .getTopLeft(find.widgetWithText(CheckedPopupMenuItem<String>, t))
            .dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    final items = tester
        .widgetList<CheckedPopupMenuItem<String>>(
          find.byType(CheckedPopupMenuItem<String>),
        )
        .toList();
    expect(items.map((i) => i.checked), [false, false, true]);
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<String>, 'Prescription'),
    );
    await tester.pumpAndSettle();
    expect(picked, [('a1', 'prescription')]);
    expect(find.byType(CheckedPopupMenuItem<String>), findsNothing);
  });

  testWidgets('WT-ATT-05 dismissing the menu changes nothing', (tester) async {
    final picked = await _pumpWithLabels(tester);
    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(picked, isEmpty);
    expect(find.byType(CheckedPopupMenuItem<String>), findsNothing);
  });

  testWidgets('WT-ATT-05 one choice or none: no label button', (tester) async {
    await _pumpWithLabels(
      tester,
      choices: const [AttachmentLabelChoice(id: 'other', text: 'Other')],
    );
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    await _pumpWithLabels(tester, choices: const []);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
  });

  testWidgets('WT-ATT-05 a busy form: the label button does nothing', (
    tester,
  ) async {
    final picked = await _pumpWithLabels(tester, enabled: false);
    await tester.tap(find.text('Other'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(CheckedPopupMenuItem<String>), findsNothing);
    expect(picked, isEmpty);
  });

  testWidgets('WT-ATT-05 the label of the other items reads in the screen '
      'reader label', (tester) async {
    await _pumpWithLabels(tester, labelId: 'report');
    expect(find.bySemanticsLabel('Label: Report'), findsOneWidget);
  });

  testWidgets('WT-ATT-05 fits at 200 % text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpWithLabels(tester, labelId: 'prescription');
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Prescription'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CheckedPopupMenuItem<String>), findsNWidgets(3));
  });
}
