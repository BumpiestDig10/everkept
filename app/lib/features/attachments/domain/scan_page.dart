import 'pending_attachment.dart';

/// One page of a document being scanned: the photo the camera took and how
/// far the user turned it (`02_FEATURES.md` §10).
final class ScanPage {
  /// Creates a page. [quarterTurns] is the clockwise rotation in steps of 90°.
  const ScanPage({required this.photo, this.quarterTurns = 0});

  /// The cleaned camera photo (a JPEG of at most 2560 px).
  final PendingAttachment photo;

  /// How often the page was turned clockwise by 90°: 0, 1, 2 or 3.
  final int quarterTurns;

  /// This page turned by another 90° clockwise.
  ScanPage rotated() =>
      ScanPage(photo: photo, quarterTurns: (quarterTurns + 1) % 4);
}
