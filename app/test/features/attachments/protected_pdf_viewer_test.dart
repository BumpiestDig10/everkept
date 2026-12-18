import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/features/attachments/data/open_pdf_gateway.dart';
import 'package:health_journal/features/attachments/data/pdf_rasterizer.dart';
import 'package:health_journal/features/attachments/providers.dart';
import 'package:health_journal/features/attachments/ui/pdf_pages_view.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/wait_until.dart';

class _FailingRasterizer implements PdfRasterizer {
  @override
  Stream<RasterPage> raster(
    Uint8List pdf, {
    List<int>? pages,
    required double dpi,
  }) => Stream.error(Exception('password protected'));
}

class _FakeOpenPdf implements OpenPdfGateway {
  _FakeOpenPdf(this.answer, this.container);

  final OpenPdfResult answer;
  final ProviderContainer Function() container;
  final List<String> paths = [];
  Uint8List? bytesSeen;
  bool? guardActive;

  @override
  Future<OpenPdfResult> open(String path) async {
    paths.add(path);
    bytesSeen = File(path).readAsBytesSync();
    guardActive = container().read(externalActivityGuardProvider).active;
    return answer;
  }
}

final Uint8List _protected = Uint8List.fromList(
  latin1.encode('%PDF-1.7 trailer << /Root 1 0 R /Encrypt 12 0 R >>'),
);
final Uint8List _corrupt = Uint8List.fromList(
  latin1.encode('%PDF-1.4 trailer << /Root 1 0 R >>'),
);

Future<void> _pump(
  WidgetTester tester, {
  required Uint8List pdf,
  required TempFiles temp,
  required OpenPdfGateway gateway,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pdfRasterizerProvider.overrideWithValue(_FailingRasterizer()),
        tempFilesProvider.overrideWithValue(temp),
        openPdfGatewayProvider.overrideWithValue(gateway),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PdfPagesView(pdf: pdf, rasterizer: _FailingRasterizer()),
        ),
      ),
    ),
  );
}

void _comeBack(WidgetTester tester) {
  final binding = tester.binding;
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    binding.handleAppLifecycleStateChanged(state);
  }
}

void main() {
  late Directory dir;
  late TempFiles temp;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('hj_prot_pdf_');
    temp = TempFiles(Directory('${dir.path}/hj_tmp'));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  List<FileSystemEntity> left() => Directory('${dir.path}/hj_tmp').existsSync()
      ? Directory('${dir.path}/hj_tmp').listSync()
      : <FileSystemEntity>[];

  testWidgets('WT-ATT-09 a password-protected PDF shows the notice and '
      'hands one temp file to the other app, deleted on return', (
    tester,
  ) async {
    late ProviderContainer container;
    final gateway = _FakeOpenPdf(OpenPdfResult.opened, () => container);
    await _pump(tester, pdf: _protected, temp: temp, gateway: gateway);
    container = ProviderScope.containerOf(
      tester.element(find.byType(PdfPagesView)),
    );
    await pumpUntil(tester, find.text('This PDF is password-protected.'));
    expect(find.text('Preview not available'), findsNothing);
    // Nothing has left the app before the button is tapped.
    expect(gateway.paths, isEmpty);
    expect(left(), isEmpty);

    await tester.tap(find.text('Open in another app'));
    await pumpUntilTrue(
      tester,
      () => gateway.paths.isNotEmpty,
      'the gateway to be called',
    );
    expect(gateway.paths, hasLength(1));
    expect(gateway.bytesSeen, _protected);
    expect(gateway.guardActive, isTrue);
    expect(left(), hasLength(1));
    expect(left().single.path, endsWith('.pdf'));
    expect(gateway.paths.single, left().single.path);

    _comeBack(tester);
    await pumpUntilTrue(tester, () => left().isEmpty, 'the temp file gone');
  });

  testWidgets('WT-ATT-09 no app for PDFs: the message shows and no temp file '
      'is left', (tester) async {
    late ProviderContainer container;
    final gateway = _FakeOpenPdf(OpenPdfResult.noApp, () => container);
    await _pump(tester, pdf: _protected, temp: temp, gateway: gateway);
    container = ProviderScope.containerOf(
      tester.element(find.byType(PdfPagesView)),
    );
    await pumpUntil(tester, find.text('Open in another app'));
    await tester.tap(find.text('Open in another app'));
    await pumpUntil(tester, find.text('No app on this phone can open PDFs.'));
    expect(gateway.paths, hasLength(1));
    await pumpUntilTrue(tester, () => left().isEmpty, 'the temp file gone');
  });

  testWidgets('WT-ATT-09 a corrupt PDF shows "Preview not available" and no '
      'button', (tester) async {
    final gateway = _FakeOpenPdf(
      OpenPdfResult.opened,
      () => throw StateError(''),
    );
    await _pump(tester, pdf: _corrupt, temp: temp, gateway: gateway);
    await pumpUntil(tester, find.text('Preview not available'));
    expect(find.text('Open in another app'), findsNothing);
    expect(find.text('This PDF is password-protected.'), findsNothing);
    expect(gateway.paths, isEmpty);
  });
}
