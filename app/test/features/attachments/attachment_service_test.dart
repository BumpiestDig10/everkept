import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/attachments/data/attachment_service.dart';
import 'package:health_journal/features/attachments/domain/attachment_error.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/attachment_rules.dart';
import 'package:image/image.dart' as img;

import 'attachment_test_support.dart';

const _slow = Timeout(Duration(minutes: 3));

Future<String> _sha(Uint8List bytes) async {
  final hash = await Sha256().hash(bytes);
  return hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

void main() {
  late FakeAttachmentPicker picker;
  late ExternalActivityGuard guard;
  late AttachmentService service;

  setUp(() {
    picker = FakeAttachmentPicker();
    guard = ExternalActivityGuard();
    service = AttachmentService(
      picker: picker,
      guard: guard,
      clock: FakeClock(DateTime(2026, 11, 18, 14, 5)),
      runner: inlineRunner,
    );
  });

  Future<AttachmentError> failureOf(Future<Object?> Function() call) async {
    try {
      await call();
    } on AttachmentError catch (error) {
      return error;
    }
    fail('expected an AttachmentError');
  }

  group('UT-ATT-01 size limit (PD-10)', () {
    test('50 MB + 1 byte is rejected with E-ATT-401, unread', () async {
      final source = FakePickedSource(
        'big.pdf',
        fakePdf(16),
        reportedLength: AttachmentRules.maxFileBytes + 1,
      );
      picker.next = source;
      final error = await failureOf(() => service.addPdfFromFiles());
      expect(error.kind, AttachmentErrorKind.tooLarge);
      expect(error.code, 'E-ATT-401');
      // The file was never loaded into memory, and the cache copy is gone.
      expect(source.reads, 0);
      expect(source.discards, 1);
    });

    test('a file whose real size is over 50 MB is rejected too', () async {
      final source = FakePickedSource(
        'liar.pdf',
        fakePdf(AttachmentRules.maxFileBytes + 1),
        reportedLength: 100,
      );
      picker.next = source;
      final error = await failureOf(() => service.addPdfFromFiles());
      expect(error.kind, AttachmentErrorKind.tooLarge);
      expect(source.discards, 1);
    });

    test('exactly 50 MB is accepted', () async {
      final bytes = fakePdf(AttachmentRules.maxFileBytes);
      final source = FakePickedSource('exact.pdf', bytes);
      picker.next = source;
      final pending = await service.addPdfFromFiles();
      expect(pending, isNotNull);
      expect(pending!.sizeBytes, AttachmentRules.maxFileBytes);
      expect(pending.mimeType, 'application/pdf');
      expect(source.discards, 1);
    }, timeout: _slow);
  });

  group('UT-ATT-02 file types (PD-10, EC-ATT-04)', () {
    final gif = Uint8List.fromList('GIF89a'.codeUnits + List.filled(40, 0));
    // An HEIC file starts with a box whose type is `ftyp`, brand `heic`.
    final heic = Uint8List.fromList([
      0, 0, 0, 24, ...'ftypheic'.codeUnits, ...List.filled(30, 0), //
    ]);
    // A Word (.docx) file is a ZIP archive.
    final docx = Uint8List.fromList([
      0x50,
      0x4B,
      0x03,
      0x04,
      ...List.filled(60, 1),
    ]);

    for (final (name, bytes) in [
      ('picture.gif', gif),
      ('IMG_0001.heic', heic),
      ('letter.docx', docx),
      ('empty.pdf', Uint8List(0)),
    ]) {
      test('$name is rejected with E-ATT-402 by every picker', () async {
        for (final add in [
          () => service.addImageFromGallery(),
          () => service.addPdfFromFiles(),
          () => service.addFromCamera(AttachmentLabel.other),
        ]) {
          final source = FakePickedSource(name, bytes);
          picker.next = source;
          final error = await failureOf(add);
          expect(error.kind, AttachmentErrorKind.unsupportedType);
          expect(error.code, 'E-ATT-402');
          expect(source.discards, 1);
        }
      });
    }

    test(
      'a PDF from the camera is refused, from the file picker it is kept',
      () async {
        picker.next = FakePickedSource('scan.pdf', fakePdf(2000));
        final error = await failureOf(
          () => service.addFromCamera(AttachmentLabel.other),
        );
        expect(error.kind, AttachmentErrorKind.unsupportedType);

        picker.next = FakePickedSource('scan.pdf', fakePdf(2000));
        final pending = await service.addPdfFromFiles();
        expect(pending!.mimeType, 'application/pdf');
        expect(pending.fileName, 'scan.pdf');
      },
    );

    test('the type comes from the content, not from the name', () async {
      picker.next = FakePickedSource('photo.pdf', jpegBytes(40, 30));
      final pending = await service.addPdfFromFiles();
      expect(pending!.mimeType, 'image/jpeg');
      expect(pending.widthPx, 40);
    });
  });

  group('UT-ATT-03 camera photos (PD-10)', () {
    test('a 4000x3000 JPEG becomes 2560x1920 at quality 85', () async {
      picker.next = FakePickedSource('cam.jpg', jpegBytes(4000, 3000));
      final pending = await service.addFromCamera(
        AttachmentLabel.medicineStrip,
      );
      expect(pending, isNotNull);
      expect(pending!.widthPx, 2560);
      expect(pending.heightPx, 1920);
      expect(pending.mimeType, 'image/jpeg');
      final stored = img.decodeJpg(pending.bytes)!;
      expect([stored.width, stored.height], [2560, 1920]);
      // Quality 85 writes this scale of the first quantisation value.
      final reference = img.encodeJpg(solidImage(16, 16), quality: 85);
      expect(
        jpegQuantizationFirstValue(pending.bytes),
        jpegQuantizationFirstValue(reference),
      );
      expect(
        jpegQuantizationFirstValue(pending.bytes),
        isNot(
          jpegQuantizationFirstValue(
            img.encodeJpg(solidImage(16, 16), quality: 95),
          ),
        ),
      );
    }, timeout: _slow);

    test('a portrait photo is scaled by its height', () async {
      picker.next = FakePickedSource('cam.jpg', jpegBytes(3000, 4000));
      final pending = await service.addFromCamera(AttachmentLabel.other);
      expect([pending!.widthPx, pending.heightPx], [1920, 2560]);
    }, timeout: _slow);

    test('a small photo is never enlarged', () async {
      picker.next = FakePickedSource('cam.jpg', jpegBytes(1000, 800));
      final pending = await service.addFromCamera(AttachmentLabel.other);
      expect([pending!.widthPx, pending.heightPx], [1000, 800]);
    });

    test(
      'the label and a date name are set, and the camera was guarded',
      () async {
        picker.next = FakePickedSource(
          'image_picker_9f3a.jpg',
          jpegBytes(80, 60),
        );
        var guardedDuringPick = false;
        picker.onPick = () => guardedDuringPick = guard.active;
        final pending = await service.addFromCamera(
          AttachmentLabel.medicineStrip,
        );
        expect(picker.calls, ['camera']);
        expect(guardedDuringPick, isTrue, reason: 'C-16, D-10');
        expect(guard.active, isFalse);
        expect(pending!.label, AttachmentLabel.medicineStrip);
        expect(pending.fileName, 'Photo_20261118_1405.jpg');
        expect(pending.id, matches(RegExp(r'^[0-9a-f-]{36}$')));
      },
    );

    test('a photo that is not an image fails with E-ATT-403', () async {
      // A JPEG header followed by garbage: the type is right, the image is not.
      final broken = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);
      final source = FakePickedSource('broken.jpg', broken);
      picker.next = source;
      final error = await failureOf(
        () => service.addFromCamera(AttachmentLabel.other),
      );
      expect(error.kind, AttachmentErrorKind.readFailed);
      expect(error.code, 'E-ATT-403');
      expect(source.discards, 1);
    });
  });

  group('UT-ATT-04 WebP to JPEG (PD-10)', () {
    test('a WebP image is stored as JPEG, with a .jpg name', () async {
      picker.next = FakePickedSource('holiday.webp', webpBytes(64, 48));
      final pending = await service.addImageFromGallery();
      expect(pending!.mimeType, 'image/jpeg');
      expect(pending.bytes[0], 0xFF);
      expect(pending.bytes[1], 0xD8);
      final stored = img.decodeJpg(pending.bytes)!;
      expect([stored.width, stored.height], [64, 48]);
      expect(pending.fileName, 'holiday.jpg');
      expect([pending.widthPx, pending.heightPx], [64, 48]);
    });

    test('a PNG from the gallery stays a PNG of the same size', () async {
      final png = pngBytes(50, 70);
      picker.next = FakePickedSource('b.png', png);
      final b = await service.addImageFromGallery();
      expect(b!.mimeType, 'image/png');
      expect([b.widthPx, b.heightPx], [50, 70]);
      expect(b.fileName, 'b.png');
    });
  });

  group('UT-ATT-10 chosen images are cleaned (PD-10, Q-34)', () {
    test(
      'a gallery JPEG with GPS and orientation 6 is upright, no EXIF',
      () async {
        final source = jpegWithExif(400, 200, orientation: 6);
        // The test file really has an EXIF block.
        expect(jpegSegmentMarkers(source), contains(0xE1));
        picker.next = FakePickedSource('trip.jpg', source);
        final pending = await service.addImageFromGallery();
        expect([pending!.widthPx, pending.heightPx], [200, 400]);
        final stored = img.decodeJpg(pending.bytes)!;
        expect([stored.width, stored.height], [200, 400]);
        expect(stored.exif.isEmpty, isTrue);
        expect(jpegSegmentMarkers(pending.bytes), isNot(contains(0xE1)));
        expect(pending.mimeType, 'image/jpeg');
      },
    );

    test('a big gallery JPEG is scaled to 2560 px at quality 85', () async {
      picker.next = FakePickedSource('wide.jpg', jpegWithExif(3200, 800));
      final pending = await service.addImageFromGallery();
      expect([pending!.widthPx, pending.heightPx], [2560, 640]);
      expect(jpegSegmentMarkers(pending.bytes), isNot(contains(0xE1)));
      final reference = img.encodeJpg(solidImage(16, 16), quality: 85);
      expect(
        jpegQuantizationFirstValue(pending.bytes),
        jpegQuantizationFirstValue(reference),
      );
    }, timeout: _slow);

    test('a file-picker JPEG is cleaned the same way', () async {
      picker.next = FakePickedSource(
        'f.jpg',
        jpegWithExif(300, 100, orientation: 8),
      );
      final pending = await service.addPdfFromFiles();
      expect([pending!.widthPx, pending.heightPx], [100, 300]);
      expect(jpegSegmentMarkers(pending.bytes), isNot(contains(0xE1)));
    });

    test('a gallery WebP becomes a big-enough JPEG without metadata', () async {
      picker.next = FakePickedSource('w.webp', webpBytes(3000, 1000));
      final pending = await service.addImageFromGallery();
      expect(pending!.mimeType, 'image/jpeg');
      expect(pending.fileName, 'w.jpg');
      expect([pending.widthPx, pending.heightPx], [2560, 853]);
      final stored = img.decodeJpg(pending.bytes)!;
      expect(stored.width, 2560);
      expect(jpegSegmentMarkers(pending.bytes), isNot(contains(0xE1)));
    }, timeout: _slow);

    test(
      'a PNG with text and EXIF chunks is re-saved with the same pixels',
      () async {
        final source = pngWithMetadata(60, 40);
        final sourceTypes = pngChunkTypes(source);
        expect(sourceTypes, containsAll(['tEXt', 'eXIf']));
        picker.next = FakePickedSource('shot.png', source);
        final pending = await service.addImageFromGallery();
        expect(pending!.mimeType, 'image/png');
        final types = pngChunkTypes(pending.bytes);
        expect(types, isNot(contains('tEXt')));
        expect(types, isNot(contains('eXIf')));
        final before = img.decodePng(source)!;
        final after = img.decodePng(pending.bytes)!;
        expect([after.width, after.height], [before.width, before.height]);
        expect(after.toUint8List(), before.toUint8List());
        expect(after.textData, anyOf(isNull, isEmpty));
      },
    );

    test('a big PNG is not resized', () async {
      picker.next = FakePickedSource('big.png', pngBytes(2800, 100));
      final pending = await service.addImageFromGallery();
      expect([pending!.widthPx, pending.heightPx], [2800, 100]);
    }, timeout: _slow);

    test('a PDF is stored byte for byte', () async {
      final pdf = fakePdf(4096);
      picker.next = FakePickedSource('keep.pdf', pdf);
      final pending = await service.addPdfFromFiles();
      expect(pending!.bytes, orderedEquals(pdf));
      expect(pending.mimeType, 'application/pdf');
    });
  });

  group('UT-ATT-05 thumbnails (05 §2.9)', () {
    Future<img.Image> thumbOf(Uint8List source, {bool camera = false}) async {
      picker.next = FakePickedSource('x', source);
      final pending = camera
          ? await service.addFromCamera(AttachmentLabel.other)
          : await service.addImageFromGallery();
      expect(pending!.thumbnailJpeg, isNotNull);
      return img.decodeJpg(pending.thumbnailJpeg!)!;
    }

    test('a big picture gets a thumbnail of at most 320 px', () async {
      final landscape = await thumbOf(jpegBytes(1600, 1200));
      expect([landscape.width, landscape.height], [320, 240]);
      final portrait = await thumbOf(pngBytes(800, 1600));
      expect([portrait.width, portrait.height], [160, 320]);
    });

    test('a small picture is not enlarged', () async {
      final thumb = await thumbOf(pngBytes(100, 50));
      expect([thumb.width, thumb.height], [100, 50]);
    });

    test('a camera photo gets one too', () async {
      final thumb = await thumbOf(jpegBytes(2000, 1000), camera: true);
      expect(thumb.width, 320);
      expect(thumb.height, 160);
    });

    test('a PDF has no thumbnail', () async {
      picker.next = FakePickedSource('a.pdf', fakePdf(500));
      final pending = await service.addPdfFromFiles();
      expect(pending!.thumbnailJpeg, isNull);
      expect(pending.widthPx, isNull);
    });
  });

  group('UT-ATT-06 SHA-256 (05 §2.9)', () {
    test('the hash is that of the stored bytes', () async {
      final pdf = fakePdf(3000);
      picker.next = FakePickedSource('a.pdf', pdf);
      final p1 = await service.addPdfFromFiles();
      expect(p1!.sha256Hex, await _sha(p1.bytes));
      expect(p1.sha256Hex, hasLength(64));

      picker.next = FakePickedSource('b.jpg', jpegBytes(90, 60));
      final p2 = await service.addImageFromGallery();
      expect(p2!.sha256Hex, await _sha(p2.bytes));

      // A converted image: the hash is of the new bytes, not the picked ones.
      final picked = jpegBytes(400, 300);
      picker.next = FakePickedSource('c.jpg', picked);
      final p3 = await service.addFromCamera(AttachmentLabel.other);
      expect(p3!.sha256Hex, await _sha(p3.bytes));
      expect(p3.sha256Hex, isNot(await _sha(picked)));
    });
  });

  group('service behaviour', () {
    test('a closed picker gives null and no error', () async {
      picker.next = null;
      expect(await service.addImageFromGallery(), isNull);
      expect(await service.addPdfFromFiles(), isNull);
      expect(await service.addFromCamera(AttachmentLabel.other), isNull);
      expect(picker.calls, ['gallery', 'file', 'camera']);
    });

    test('the picker errors pass through, and the guard is released', () async {
      picker.error = const AttachmentError(
        AttachmentErrorKind.cameraUnavailable,
      );
      final error = await failureOf(
        () => service.addFromCamera(AttachmentLabel.other),
      );
      expect(error.kind, AttachmentErrorKind.cameraUnavailable);
      expect(error.code, isNull);
      expect(guard.active, isFalse);
    });

    test(
      'the gallery keeps the picker name and the label can be set',
      () async {
        picker.next = FakePickedSource('Blood test.png', pngBytes(30, 30));
        final pending = await service.addImageFromGallery(
          label: AttachmentLabel.report,
        );
        expect(pending!.fileName, 'Blood test.png');
        expect(pending.label, AttachmentLabel.report);
        expect(guard.active, isFalse);
      },
    );

    test('an image over the pixel limit is "too large to process" '
        '(EC-ATT-06, E-ATT-401)', () async {
      final old = img.Decoder.defaultMaxPixels;
      img.Decoder.defaultMaxPixels = 5000;
      addTearDown(() => img.Decoder.defaultMaxPixels = old);
      final source = FakePickedSource('huge.jpg', jpegBytes(100, 100));
      picker.next = source;
      final error = await failureOf(
        () => service.addFromCamera(AttachmentLabel.other),
      );
      expect(error.kind, AttachmentErrorKind.imageTooLarge);
      expect(error.code, 'E-ATT-401');
      expect(source.discards, 1);
    });

    test('a read error becomes E-ATT-403 and the copy is discarded', () async {
      final source = _ThrowingSource();
      picker.next = source;
      final error = await failureOf(() => service.addPdfFromFiles());
      expect(error.kind, AttachmentErrorKind.readFailed);
      expect(source.discards, 1);
    });

    test('the default runner works across a real isolate', () async {
      final real = AttachmentService(
        picker: picker,
        guard: guard,
        clock: FakeClock(DateTime(2026, 11, 18)),
      );
      picker.next = FakePickedSource('real.jpg', jpegBytes(300, 200));
      final pending = await real.addFromCamera(AttachmentLabel.other);
      expect([pending!.widthPx, pending.heightPx], [300, 200]);
      expect(pending.sha256Hex, await _sha(pending.bytes));
    });
  });
}

class _ThrowingSource extends FakePickedSource {
  _ThrowingSource() : super('cloud.pdf', Uint8List(0));

  @override
  Future<Uint8List> readAsBytes() async => throw Exception('download failed');
}
