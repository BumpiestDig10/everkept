import 'package:flutter/foundation.dart';

import '../domain/attachment_label.dart';
import '../domain/attachment_viewer_result.dart';
import '../domain/pending_attachment.dart';
import '../domain/record_attachment.dart';

/// An attachment as the form shows it, saved or not yet saved.
final class EditableAttachment {
  /// Creates the value.
  const EditableAttachment({
    required this.id,
    required this.fileName,
    required this.label,
    required this.isPdf,
    required this.isPending,
    this.thumbnailJpeg,
    this.pending,
    this.dataMissing = false,
  });

  /// True when the saved attachment's data is missing.
  final bool dataMissing;

  /// The attachment id.
  final String id;

  /// The name, with a rename already applied.
  final String fileName;

  /// The label, with a change already applied.
  final AttachmentLabel label;

  /// True for a PDF.
  final bool isPdf;

  /// True when it is only in memory until the record is saved.
  final bool isPending;

  /// The thumbnail, or `null`.
  final Uint8List? thumbnailJpeg;

  /// The in-memory attachment when [isPending].
  final PendingAttachment? pending;
}

/// What a record form does with its attachments before saving: adding,
/// removing, renaming and relabelling are only remembered here, and
/// [changes] hands them to the repository when the record is saved, so
/// "Discard changes" undoes all of it (`02_FEATURES.md` §10, Q-36).
class AttachmentsEditorController extends ChangeNotifier {
  /// Creates the controller with the saved attachments of the record.
  AttachmentsEditorController([List<RecordAttachment> saved = const []])
    : _saved = List.of(saved);

  final List<RecordAttachment> _saved;
  final List<PendingAttachment> _added = [];
  final Set<String> _removed = {};
  final Map<String, AttachmentLabel> _labels = {};
  final Map<String, String> _names = {};

  /// The attachments to show, in order: the saved ones, then the new ones.
  List<EditableAttachment> get items => [
    for (final a in _saved)
      if (!_removed.contains(a.id))
        EditableAttachment(
          id: a.id,
          fileName: _names[a.id] ?? a.fileName,
          label: _labels[a.id] ?? a.label,
          isPdf: a.isPdf,
          isPending: false,
          thumbnailJpeg: a.thumbnailJpeg,
          dataMissing: a.dataMissing,
        ),
    for (final p in _added)
      EditableAttachment(
        id: p.id,
        fileName: p.fileName,
        label: p.label,
        isPdf: p.isPdf,
        isPending: true,
        thumbnailJpeg: p.thumbnailJpeg,
        pending: p,
      ),
  ];

  /// How many attachments the record has now.
  int get count => items.length;

  /// True when anything differs from what was saved.
  bool get isDirty =>
      _added.isNotEmpty ||
      _removed.isNotEmpty ||
      _labels.isNotEmpty ||
      _names.isNotEmpty;

  /// The changes for the repository.
  AttachmentChanges get changes => AttachmentChanges(
    added: List.unmodifiable(_added),
    removedIds: Set.unmodifiable(_removed),
    labels: Map.unmodifiable(_labels),
    names: Map.unmodifiable(_names),
  );

  /// Sets the saved attachments once they are loaded (edit form).
  void setSaved(List<RecordAttachment> saved) {
    _saved
      ..clear()
      ..addAll(saved);
    notifyListeners();
  }

  /// Adds a new attachment.
  void add(PendingAttachment pending) {
    _added.add(pending);
    notifyListeners();
  }

  /// Removes the attachment [id] (a saved one is erased with the record's
  /// next save).
  void remove(String id) {
    final before = _added.length;
    _added.removeWhere((p) => p.id == id);
    if (_added.length == before) {
      _removed.add(id);
      _labels.remove(id);
      _names.remove(id);
    }
    notifyListeners();
  }

  /// Sets the label of the attachment [id].
  void setLabel(String id, AttachmentLabel label) {
    final index = _added.indexWhere((p) => p.id == id);
    if (index >= 0) {
      _added[index] = _added[index].copyWith(label: label);
    } else {
      final saved = _saved.where((a) => a.id == id);
      if (saved.isNotEmpty && saved.first.label == label) {
        _labels.remove(id);
      } else {
        _labels[id] = label;
      }
    }
    notifyListeners();
  }

  /// Applies what the viewer handed back for the attachment [id].
  void applyViewerResult(String id, AttachmentViewerResult? result) {
    if (result == null) return;
    if (result.deleted) return remove(id);
    final name = result.newName;
    if (name == null) return;
    final index = _added.indexWhere((p) => p.id == id);
    if (index >= 0) {
      _added[index] = _added[index].copyWith(fileName: name);
    } else {
      _names[id] = name;
    }
    notifyListeners();
  }
}
