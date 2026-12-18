import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/recycle_bin/data/bin_repository.dart';
import 'package:health_journal/features/recycle_bin/domain/bin_entry.dart';

import 'fake_profiles_repository.dart';

/// An in-memory [BinRepository] for widget tests.
class FakeBinRepository implements BinRepository {
  /// Creates the fake with [entries]. [profiles], when given, receives a
  /// profile that is restored from the bin (so the guard and the switcher see
  /// it). [clashingNames] are profile names that need a new name.
  FakeBinRepository({
    List<BinEntry> entries = const [],
    this.profiles,
    this.clashingNames = const {},
  }) : entries = [...entries];

  /// What is in the bin.
  final List<BinEntry> entries;

  /// The profiles that a restored profile joins.
  final FakeProfilesRepository? profiles;

  /// Profile names that clash until a new name is given.
  final Set<String> clashingNames;

  /// When set, `restore` throws it (a refused activity restore, Q-50).
  Exception? restoreError;

  /// How often [purgeExpired] ran.
  int purges = 0;

  /// The new names that were passed to [restore].
  final List<String?> restoreNames = [];

  @override
  Future<List<BinEntry>> list() async => List.of(entries);

  @override
  Future<bool> hasDeletedProfile() async =>
      entries.any((e) => e.kind == BinKind.profile);

  @override
  Future<BinRestoreResult> restore(BinEntry entry, {String? newName}) async {
    restoreNames.add(newName);
    final failure = restoreError;
    if (failure != null) throw failure;
    final index = entries.indexWhere((e) => e.id == entry.id);
    if (index < 0) return BinRestoreResult.notFound;
    if (entry.kind != BinKind.profile && entry.profileDeleted) {
      return BinRestoreResult.profileDeleted;
    }
    if (entry.kind == BinKind.profile) {
      if (newName == null && clashingNames.contains(entry.profileName)) {
        return BinRestoreResult.nameClash;
      }
      profiles?.addExisting(
        Profile(id: entry.id, name: newName ?? entry.profileName),
      );
    }
    entries.removeAt(index);
    return BinRestoreResult.restored;
  }

  @override
  Future<void> eraseNow(BinEntry entry) async =>
      entries.removeWhere((e) => e.id == entry.id);

  @override
  Future<void> emptyBin() async => entries.clear();

  @override
  Future<int> purgeExpired() async => ++purges;
}
