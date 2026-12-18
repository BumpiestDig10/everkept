import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart' show XFile;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/attachments/data/attachment_service.dart';
import 'package:health_journal/features/attachments/domain/attachment_error.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/platform/plugin_attachment_picker.dart';
import 'package:health_journal/features/attachments/ui/attachment_error_text.dart';
import 'package:health_journal/l10n/app_localizations_en.dart';
import 'package:image/image.dart' as img;

import 'attachment_test_support.dart';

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

  group('UT-ATT-08 a closed picker and the temp files', () {
    test(
      'a cancelled picker returns null with no error, for every source',
      () async {
        picker.next = null;
        expect(await service.addFromCamera(AttachmentLabel.other), isNull);
        expect(await service.addImageFromGallery(), isNull);
        expect(await service.addPdfFromFiles(), isNull);
        expect(picker.calls, ['camera', 'gallery', 'file']);
        expect(guard.active, isFalse);
      },
    );

    test('the picker copy is deleted after a success, a refusal and a '
        'failure', () async {
      final ok = FakePickedSource('a.jpg', jpegBytes(30, 20));
      picker.next = ok;
      await service.addImageFromGallery();

      final gif = Uint8List.fromList([71, 73, 70, 56, 57, 97, 0, 0]);
      final refused = FakePickedSource('a.gif', gif);
      picker.next = refused;
      await expectLater(
        service.addImageFromGallery(),
        throwsA(isA<AttachmentError>()),
      );

      final garbage = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0, 1]);
      final broken = FakePickedSource('b.jpg', garbage);
      picker.next = broken;
      await expectLater(
        service.addFromCamera(AttachmentLabel.other),
        throwsA(isA<AttachmentError>()),
      );
      expect([ok.discards, refused.discards, broken.discards], [1, 1, 1]);
    });

    test('a real cache copy is deleted, the users own file is not', () async {
      final base = await Directory.systemTemp.createTemp('hj_att_test_');
      addTearDown(() => base.delete(recursive: true));
      final cache = Directory('${base.path}/cache')..createSync();
      final cached = File('${cache.path}/image_picker123.jpg')
        ..writeAsBytesSync(jpegBytes(20, 20));
      final original = File('${base.path}/DCIM_photo.jpg')
        ..writeAsBytesSync(jpegBytes(20, 20));

      final source = XFilePickedSource(XFile(cached.path), cache);
      expect(await source.length(), cached.lengthSync());
      expect((await source.readAsBytes()).length, cached.lengthSync());
      await source.discard();
      expect(cached.existsSync(), isFalse);
      // Discarding twice is harmless.
      await source.discard();

      // A plugin that handed over the original must never make us delete it.
      await XFilePickedSource(XFile(original.path), cache).discard();
      expect(original.existsSync(), isTrue);
      await deleteCacheCopy(null, cache);
      // A path that only starts like one inside the cache.
      await deleteCacheCopy('${cache.path}/../DCIM_photo.jpg', cache);
      expect(original.existsSync(), isTrue);
    });
  });

  group('UT-ATT-09 EXIF orientation (EC-ATT-10)', () {
    Future<img.Image> takeUpright(Uint8List jpeg) async {
      picker.next = FakePickedSource('cam.jpg', jpeg);
      final pending = await service.addFromCamera(AttachmentLabel.other);
      return img.decodeJpg(pending!.bytes)!;
    }

    test('orientation 6 is stored upright after downscaling', () async {
      // Stored as 3200 x 1600 with red on the left and blue on the right,
      // "turn 90 degrees clockwise": shown upright it is 1600 x 3200, red on
      // top and blue below.
      final stored = await takeUpright(halvesJpeg(3200, 1600, orientation: 6));
      expect([stored.width, stored.height], [1280, 2560]);
      final top = stored.getPixel(640, 200);
      final bottom = stored.getPixel(640, 2300);
      expect(top.r, greaterThan(150));
      expect(top.b, lessThan(100));
      expect(bottom.b, greaterThan(150));
      expect(bottom.r, lessThan(100));
      expect(stored.exif.isEmpty, isTrue);
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('orientation 8 turns the other way', () async {
      final stored = await takeUpright(halvesJpeg(400, 200, orientation: 8));
      expect([stored.width, stored.height], [200, 400]);
      // Turned 90 degrees counter-clockwise, red (left) ends at the bottom.
      expect(stored.getPixel(100, 50).b, greaterThan(150));
      expect(stored.getPixel(100, 350).r, greaterThan(150));
    });

    test('orientation 1 is left as it is', () async {
      final stored = await takeUpright(halvesJpeg(400, 200));
      expect([stored.width, stored.height], [400, 200]);
      expect(stored.getPixel(50, 100).r, greaterThan(150));
      expect(stored.getPixel(350, 100).b, greaterThan(150));
    });
  });

  group('lost photo after process death (EC-ATT-07)', () {
    test('a photo taken before the app was killed is recovered and cleaned '
        'like a camera photo', () async {
      final lost = FakePickedSource(
        'x.jpg',
        jpegWithExif(300, 100, orientation: 6),
      );
      picker.lost = lost;
      final pending = await service.recoverLostPhoto(
        label: AttachmentLabel.medicineStrip,
      );
      expect(picker.lostCalls, 1);
      expect([pending!.widthPx, pending.heightPx], [100, 300]);
      expect(pending.label, AttachmentLabel.medicineStrip);
      expect(pending.fileName, 'Photo_20261118_1405.jpg');
      expect(lost.discards, 1);
      // No picker screen opened.
      expect(picker.calls, isEmpty);
    });

    test('nothing lost: null, no error', () async {
      picker.lost = null;
      expect(await service.recoverLostPhoto(), isNull);
      expect(picker.lostCalls, 1);
    });

    test('a lost file that cannot be used attaches nothing', () async {
      final gif = Uint8List.fromList([71, 73, 70, 56, 57, 97, 0, 0]);
      final lost = FakePickedSource('x.gif', gif);
      picker.lost = lost;
      expect(await service.recoverLostPhoto(), isNull);
      expect(lost.discards, 1);

      picker.lost = null;
      picker.error = const AttachmentError(AttachmentErrorKind.readFailed);
      expect(await service.recoverLostPhoto(), isNull);
    });
  });

  test('every failure has a friendly message (EC-ATT-01, EC-ATT-04, '
      'EC-ATT-06)', () {
    final texts = AppLocalizationsEn();
    String text(AttachmentErrorKind kind) =>
        attachmentErrorText(texts, AttachmentError(kind));
    expect(
      text(AttachmentErrorKind.cameraUnavailable),
      contains('No camera app available'),
    );
    expect(text(AttachmentErrorKind.tooLarge), contains('50 MB'));
    expect(
      text(AttachmentErrorKind.imageTooLarge),
      contains('too large to process'),
    );
    expect(text(AttachmentErrorKind.unsupportedType), contains('JPEG or PNG'));
    expect(text(AttachmentErrorKind.readFailed), contains('read the file'));
    for (final kind in AttachmentErrorKind.values) {
      expect(text(kind), isNot(contains('E-ATT')), reason: 'no internal codes');
    }
  });
}
