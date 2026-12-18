import 'dart:typed_data';

import 'attachment_label.dart';
import 'pending_attachment.dart';

/// A saved attachment of a record as its form and detail screen show it.
final class RecordAttachment {
  /// Creates the value.
  const RecordAttachment({
    required this.id,
    required this.label,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.dataMissing,
    this.thumbnailJpeg,
  });

  /// The attachment id.
  final String id;

  /// Its label (Report, Prescription, Other, …).
  final AttachmentLabel label;

  /// The file name shown to the user.
  final String fileName;

  /// `image/jpeg`, `image/png` or `application/pdf`.
  final String mimeType;

  /// The stored size in bytes.
  final int sizeBytes;

  /// True when the data is missing (restored from a backup without them).
  final bool dataMissing;

  /// The thumbnail, or `null` (a PDF has none).
  final Uint8List? thumbnailJpeg;

  /// True for a PDF.
  bool get isPdf => mimeType == 'application/pdf';
}

/// What the user changed about a record's attachments in its form. The record
/// repository applies all of it inside the transaction of the record's save,
/// so "Discard changes" leaves everything as it was (`02` §10, Q-36).
final class AttachmentChanges {
  /// Creates the changes; every part may be left out.
  const AttachmentChanges({
    this.added = const [],
    this.removedIds = const {},
    this.labels = const {},
    this.names = const {},
  });

  /// No change at all.
  static const AttachmentChanges none = AttachmentChanges();

  /// New attachments to save with the record.
  final List<PendingAttachment> added;

  /// Ids of saved attachments to erase (deleted in the viewer or the strip).
  final Set<String> removedIds;

  /// New labels of saved attachments, by id.
  final Map<String, AttachmentLabel> labels;

  /// New file names of saved attachments, by id (Rename in the viewer).
  final Map<String, String> names;

  /// True when nothing changes.
  bool get isEmpty =>
      added.isEmpty && removedIds.isEmpty && labels.isEmpty && names.isEmpty;
}
