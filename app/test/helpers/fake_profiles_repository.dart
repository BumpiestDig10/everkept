import 'dart:async';

import 'package:health_journal/core/db/norm.dart';
import 'package:health_journal/features/profiles/data/profiles_repository.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';

/// An in-memory [ProfilesRepository] for widget tests. It follows the same
/// rules as the drift one (unique names, active profile bookkeeping); the
/// drift one is tested against a real database.
class FakeProfilesRepository implements ProfilesRepository {
  /// Creates the fake with [initial] profiles; the first one is active.
  FakeProfilesRepository([List<Profile> initial = const []]) {
    _profiles.addAll(initial);
    _active = initial.isEmpty ? null : initial.first.id;
  }

  final List<Profile> _profiles = [];
  String? _active;
  int _next = 1;
  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );

  /// The profiles that are not in the bin.
  List<Profile> get profiles => List.unmodifiable(_profiles);

  /// The id of the active profile.
  String? get activeId => _active;

  @override
  Stream<List<Profile>> watchActive() async* {
    yield profiles;
    await for (final _ in _changes.stream) {
      yield profiles;
    }
  }

  @override
  Stream<String?> watchActiveId() async* {
    yield _active;
    await for (final _ in _changes.stream) {
      yield _active;
    }
  }

  /// Adds a profile as if it came back from the bin: it becomes active when
  /// there is no active profile.
  void addExisting(Profile profile) {
    _profiles.add(profile);
    _active ??= profile.id;
    _changes.add(null);
  }

  @override
  Future<Profile?> byId(String id) async =>
      _profiles.where((p) => p.id == id).firstOrNull;

  bool _taken(String name, {String? excludeId}) => _profiles.any(
    (p) => p.id != excludeId && normalize(p.name) == normalize(name),
  );

  @override
  Future<ProfileSaveResult> create(ProfileInput input) async {
    if (_taken(input.name)) {
      return const ProfileSaveResult(ProfileSaveOutcome.nameTaken);
    }
    final id = 'p${_next++}';
    _profiles.add(
      Profile(
        id: id,
        name: input.name,
        dateOfBirth: input.dateOfBirth,
        doctorNotes: input.doctorNotes,
      ),
    );
    _active ??= id;
    _changes.add(null);
    return ProfileSaveResult(ProfileSaveOutcome.saved, id);
  }

  @override
  Future<ProfileSaveResult> update(String id, ProfileInput input) async {
    if (_taken(input.name, excludeId: id)) {
      return const ProfileSaveResult(ProfileSaveOutcome.nameTaken);
    }
    final index = _profiles.indexWhere((p) => p.id == id);
    _profiles[index] = Profile(
      id: id,
      name: input.name,
      dateOfBirth: input.dateOfBirth,
      doctorNotes: input.doctorNotes,
    );
    _changes.add(null);
    return ProfileSaveResult(ProfileSaveOutcome.saved, id);
  }

  @override
  Future<void> setActive(String id) async {
    _active = id;
    _changes.add(null);
  }

  @override
  Future<void> softDelete(String id) async {
    _profiles.removeWhere((p) => p.id == id);
    if (_active == id) _active = _profiles.firstOrNull?.id;
    _changes.add(null);
  }
}
