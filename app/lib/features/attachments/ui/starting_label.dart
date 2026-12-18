import '../../../core/ui/attachment_strip.dart';
import '../domain/attachment_label.dart';

/// The label a new attachment starts with (`02_FEATURES.md` §10, owner Q-35):
/// [AttachmentLabel.other] for every source, [AttachmentLabel.medicineStrip]
/// for "Scan medicine" (D-22). It does not depend on the record type; the
/// user can change it afterwards in the label menu of the strip.
AttachmentLabel startingLabelFor(AttachmentSource source) =>
    source == AttachmentSource.scanMedicine
    ? AttachmentLabel.medicineStrip
    : AttachmentLabel.other;
