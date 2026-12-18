import 'report_plan.dart';

/// 1 MB, counted as 1024 × 1024 bytes, as the 50 MB file limit is.
const int _megabyte = 1024 * 1024;

/// Above this many megabytes of attachments the app asks before it goes on
/// (`02_FEATURES.md` §13, owner Q-57).
const int kLargeExportMegabytes = 100;

/// The estimated size in bytes of the attachments in the plan's [slots]: each
/// image's stored size, and 1 MB per page of each attached PDF, or its stored
/// size when its page count is not in [pageCounts].
int estimateAttachmentBytes(
  Iterable<ReportAttachmentSlot> slots,
  Map<String, int?> pageCounts,
) {
  var total = 0;
  for (final slot in slots) {
    final pages = slot.isPdf ? pageCounts[slot.attachmentId] : null;
    total += pages == null || pages <= 0 ? slot.sizeBytes : pages * _megabyte;
  }
  return total;
}

/// The "about n MB" to warn with, rounded up to a whole MB, or `null` when
/// [bytes] is at most 100 MB.
int? largeExportWarningMegabytes(int bytes) =>
    bytes > kLargeExportMegabytes * _megabyte
    ? (bytes / _megabyte).ceil()
    : null;
