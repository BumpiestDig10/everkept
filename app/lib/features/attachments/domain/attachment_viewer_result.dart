/// What the viewer hands back to the screen that opened it (`02_FEATURES.md`
/// §10). The viewer itself writes nothing: a rename or a delete takes effect
/// when the record is saved, so leaving a form with "Discard changes" also
/// discards them. A viewer that changed nothing returns `null`.
final class AttachmentViewerResult {
  /// Creates the result.
  const AttachmentViewerResult({this.newName, this.deleted = false});

  /// The new file name, or `null` when it was not renamed.
  final String? newName;

  /// True when the user chose Delete (the attachment is erased for good with
  /// the record's next save; it does not go to Recently deleted).
  final bool deleted;
}
