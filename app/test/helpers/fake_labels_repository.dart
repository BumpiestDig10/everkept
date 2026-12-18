import 'dart:async';

import 'package:health_journal/core/db/norm.dart';
import 'package:health_journal/features/labels/data/labels_repository.dart';
import 'package:health_journal/features/labels/domain/label.dart';

/// An in-memory [LabelsRepository] for widget tests.
class FakeLabelsRepository implements LabelsRepository {
  /// Creates the fake with [initial] labels.
  FakeLabelsRepository([List<Label> initial = const []]) {
    _labels.addAll(initial);
  }

  final List<Label> _labels = [];
  int _next = 1;
  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );

  /// All labels.
  List<Label> get labels => List.unmodifiable(_labels);

  List<Label> _of(LabelType type) =>
      _labels.where((l) => l.type == type).toList()
        ..sort((a, b) => normalize(a.value).compareTo(normalize(b.value)));

  @override
  Stream<List<Label>> watch(LabelType type) async* {
    yield _of(type);
    await for (final _ in _changes.stream) {
      yield _of(type);
    }
  }

  @override
  Future<void> ensure(LabelType type, String value) async {
    final text = value.trim();
    if (text.isEmpty) return;
    if (_labels.any(
      (l) => l.type == type && normalize(l.value) == normalize(text),
    )) {
      return;
    }
    _labels.add(Label(id: 'l${_next++}', type: type, value: text));
    _changes.add(null);
  }

  @override
  Future<LabelRenameResult> rename(String id, String newValue) async {
    final text = newValue.trim();
    if (text.isEmpty || text.runes.length > maxLabelLength) {
      return LabelRenameResult.invalid;
    }
    final index = _labels.indexWhere((l) => l.id == id);
    if (index < 0) return LabelRenameResult.notFound;
    final current = _labels[index];
    final clash = _labels.any(
      (l) =>
          l.id != id &&
          l.type == current.type &&
          normalize(l.value) == normalize(text),
    );
    if (clash) return LabelRenameResult.clash;
    _labels[index] = Label(id: id, type: current.type, value: text);
    _changes.add(null);
    return LabelRenameResult.renamed;
  }

  @override
  Future<void> delete(String id) async {
    _labels.removeWhere((l) => l.id == id);
    _changes.add(null);
  }
}
