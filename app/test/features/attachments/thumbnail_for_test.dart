import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/attachments/data/attachment_processor.dart';
import 'package:health_journal/features/attachments/domain/attachment_rules.dart';
import 'package:image/image.dart' as img;

/// A picture with detail (stripes) and a gradient, not a single colour.
img.Image picture() {
  final source = img.Image(width: 1000, height: 800);
  for (final p in source) {
    final stripe = ((p.x ~/ 9) + (p.y ~/ 7)).isEven ? 60 : 0;
    p.setRgb(
      p.x * 195 ~/ source.width + stripe,
      p.y * 195 ~/ source.height + stripe,
      (p.x * 7 + p.y * 3) % 256,
    );
  }
  return source;
}

Future<String> sha256Of(List<int> bytes) async =>
    (await Sha256().hash(bytes)).bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();

/// Another picture of the same size: the gradient runs the other way, and
/// large squares replace the stripes.
img.Image otherPicture() {
  final source = img.Image(width: 1000, height: 800);
  for (final p in source) {
    final square = ((p.x ~/ 125) + (p.y ~/ 100)).isEven ? 60 : 0;
    p.setRgb(
      (source.height - p.y) * 195 ~/ source.height + square,
      (source.width - p.x) * 195 ~/ source.width + square,
      128,
    );
  }
  return source;
}

/// The mean difference per colour channel (of 255) of two pictures.
double meanDifference(img.Image a, img.Image b) {
  var sum = 0.0;
  for (var y = 0; y < a.height; y++) {
    for (var x = 0; x < a.width; x++) {
      final p = a.getPixel(x, y);
      final q = b.getPixel(x, y);
      sum += (p.r - q.r).abs() + (p.g - q.g).abs() + (p.b - q.b).abs();
    }
  }
  return sum / (a.width * a.height * 3);
}

void main() {
  Future<ProcessedAttachment> process(
    AttachmentFileType type,
    Uint8List bytes,
  ) async => (await processAttachment(
    ProcessRequest(bytes: bytes, type: type, fromCamera: false),
  )).result!;

  test('UT-ATT-15 thumbnailFor: a PNG exactly, a JPEG nearly; processing is '
      'unchanged', () async {
    final source = picture();
    final jpeg = await process(
      AttachmentFileType.jpeg,
      img.encodeJpg(source, quality: 95),
    );
    final png = await process(AttachmentFileType.png, img.encodePng(source));

    // The values processAttachment gave before thumbnailFor was added (Q-72).
    expect(
      await sha256Of(jpeg.bytes),
      'f6a120b8fee56edd7b691b2d8c92b222363fdf9bf83ea7aa06a38b686feae75a',
    );
    expect(
      await sha256Of(jpeg.thumbnailJpeg!),
      'dffe2cf84087cee543686b229b41950dab5aa6fbfc7ab2d85f458130216f36d7',
    );
    expect(
      await sha256Of(png.bytes),
      '3ad550984d4d991431e4d74bc6a46deb9ced73d9d5bf164add4a630f21068c5d',
    );
    expect(
      await sha256Of(png.thumbnailJpeg!),
      '73ef77c8d583016ad2e00d036f725fdf8de6225d8d8aaffab6b48d5a09555dd4',
    );

    expect(thumbnailFor(png.bytes, 'image/png'), png.thumbnailJpeg);

    final again = img.decodeJpg(thumbnailFor(jpeg.bytes, 'image/jpeg')!)!;
    final first = img.decodeJpg(jpeg.thumbnailJpeg!)!;
    expect((again.width, again.height), (first.width, first.height));
    expect(again.width, lessThanOrEqualTo(AttachmentRules.thumbnailMaxSide));
    final difference = meanDifference(again, first);
    printOnFailure('mean difference per channel: $difference');
    expect(difference, lessThanOrEqualTo(5));

    // The same comparison tells a wrong thumbnail apart (Q-73).
    final turned = meanDifference(again, img.copyRotate(first, angle: 180));
    printOnFailure('turned by 180 degrees: $turned');
    expect(turned, greaterThanOrEqualTo(20));
    final other = await process(
      AttachmentFileType.jpeg,
      img.encodeJpg(otherPicture(), quality: 95),
    );
    final different = meanDifference(
      again,
      img.decodeJpg(other.thumbnailJpeg!)!,
    );
    printOnFailure('another picture: $different');
    expect(different, greaterThanOrEqualTo(20));

    final pdf = Uint8List.fromList('%PDF-1.4 test'.codeUnits);
    expect(thumbnailFor(pdf, 'application/pdf'), isNull);
    final broken = Uint8List.fromList([1, 2, 3, 4, 5]);
    for (final type in ['image/jpeg', 'image/png']) {
      expect(thumbnailFor(broken, type), isNull);
      expect(thumbnailFor(Uint8List(0), type), isNull);
    }
    expect(thumbnailFor(jpeg.bytes.sublist(0, 20), 'image/jpeg'), isNull);
  });
}
