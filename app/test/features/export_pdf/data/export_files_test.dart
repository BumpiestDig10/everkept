import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/features/export_pdf/data/export_failure.dart';
import 'package:health_journal/features/export_pdf/data/export_session.dart';
import 'package:health_journal/features/export_pdf/data/export_temp_store.dart';
import 'package:health_journal/features/export_pdf/domain/pdf_export_error.dart';

const _full = FileSystemException(
  'write failed',
  'x',
  OSError('No space left on device', 28),
);

void main() {
  late Directory dir;
  late TempFiles temp;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('hj_export_test_');
    temp = TempFiles(Directory('${dir.path}/hj_tmp'));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  List<FileSystemEntity> left() =>
      temp.root.existsSync() ? temp.root.listSync() : const [];

  final bytes = Uint8List.fromList([1, 2, 3, 4]);

  test('WT-PDF-04 each failure has its code', () {
    String code(Object error) => pdfExportErrorFor(error).code;

    expect(code(const OutOfMemoryError()), 'E-PDF-501');
    expect(
      code(const PdfExportError(PdfExportErrorKind.textImageFailed)),
      'E-PDF-502',
    );
    expect(
      code(const PdfExportError(PdfExportErrorKind.unsafeTextInPdf)),
      'E-PDF-503',
    );
    expect(code(_full), 'E-PDF-504');
    expect(
      code(const FileSystemException('denied', 'x', OSError('denied', 13))),
      'E-PDF-505',
    );
    expect(code(const FileSystemException('no OS error')), 'E-PDF-505');
    expect(code(StateError('x')), 'E-PDF-505');
  });

  test('WT-PDF-04 a half-written temp file is deleted when the storage is '
      'full', () async {
    final store = AppExportTempStore(
      temp,
      writeBytes: (file, bytes) async {
        file.writeAsBytesSync(bytes.sublist(0, 2));
        throw _full;
      },
    );

    await expectLater(store.write(bytes), throwsA(same(_full)));
    expect(left(), isEmpty);
  });

  test('WT-PDF-08 a real temp file: written, handed over, deleted; a later '
      'hand-over writes a new one', () async {
    final store = AppExportTempStore(temp);
    final first = await store.write(bytes);
    final session = ExportSession(
      bytes: bytes,
      fileName: 'a.pdf',
      store: store,
      firstPath: first,
    );
    final seen = <String>[];
    Future<void> handOver(String path, String name) async {
      expect(File(path).readAsBytesSync(), bytes);
      expect(name, 'a.pdf');
      seen.add(path);
    }

    expect(await session.deliver(handOver), DeliverResult.done);
    expect(left(), isEmpty);
    expect(await session.deliver(handOver), DeliverResult.done);
    expect(left(), isEmpty);
    expect(seen.first, first);
    expect(seen.last, isNot(first));

    // A failing sheet still loses its file.
    expect(
      await session.deliver((_, _) async => throw StateError('no')),
      DeliverResult.failed,
    );
    expect(left(), isEmpty);
  });

  test('WT-PDF-08 closing the session deletes the unused file, and one that '
      'is being handed over', () async {
    final store = AppExportTempStore(temp);
    final unused = ExportSession(
      bytes: bytes,
      fileName: 'a.pdf',
      store: store,
      firstPath: await store.write(bytes),
    );
    expect(left(), hasLength(1));
    await unused.close();
    expect(left(), isEmpty);

    final busy = ExportSession(bytes: bytes, fileName: 'a.pdf', store: store);
    await busy.deliver((path, _) async {
      await busy.close();
      expect(File(path).existsSync(), isFalse);
    });
    expect(left(), isEmpty);
    // After closing nothing is handed over or left behind.
    var called = false;
    await busy.deliver((_, _) async => called = true);
    expect(called, isFalse);
    expect(left(), isEmpty);
  });
}
