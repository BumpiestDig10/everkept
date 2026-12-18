import 'pending_attachment.dart';

/// How the attachment viewer is opened: the `extra` of the route
/// `/attachments/:id` (`03_UI_SCREENS.md` §2, owner Q-36).
final class AttachmentViewerArgs {
  /// Creates the arguments. Opened without any, the viewer is view-only.
  const AttachmentViewerArgs({this.fromForm = false, this.pending});

  /// True when a record's form opened the viewer: [Rename] and [Delete] are
  /// offered and their result is applied when the record is saved. From a
  /// detail screen the viewer is view-only; attachments are changed through
  /// [Edit].
  final bool fromForm;

  /// An attachment that is only in memory (not saved yet), or `null`. Such an
  /// attachment always belongs to a form.
  final PendingAttachment? pending;
}
