import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/ui/attachment_strip.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/ui/starting_label.dart';

void main() {
  test('UT-ATT-12 every source starts as Other, Scan medicine as '
      'Medicine strip', () {
    for (final source in [
      AttachmentSource.takePhoto,
      AttachmentSource.chooseImage,
      AttachmentSource.choosePdf,
      AttachmentSource.scanDocument,
    ]) {
      expect(
        startingLabelFor(source),
        AttachmentLabel.other,
        reason: '$source',
      );
    }
    expect(
      startingLabelFor(AttachmentSource.scanMedicine),
      AttachmentLabel.medicineStrip,
    );
  });

  test('UT-ATT-12 the menu order is not the starting label', () {
    // Report is first in the visit menu, but a new attachment is still Other.
    final menu = AttachmentLabel.forOwner('doctor_visit');
    expect(menu.first, AttachmentLabel.report);
    for (final source in AttachmentSource.values) {
      if (source == AttachmentSource.scanMedicine) continue;
      expect(startingLabelFor(source), isNot(menu.first));
    }
    // Every record type's menu offers the starting labels it can get.
    expect(
      AttachmentLabel.forOwner('medicine'),
      contains(AttachmentLabel.other),
    );
    expect(
      AttachmentLabel.forOwner('medicine'),
      contains(startingLabelFor(AttachmentSource.scanMedicine)),
    );
  });
}
