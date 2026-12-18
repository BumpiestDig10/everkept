import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/core_tables.dart';

part 'profiles_dao.g.dart';

/// Queries for `profiles`.
@DriftAccessor(tables: [Profiles])
class ProfilesDao extends DatabaseAccessor<AppDatabase>
    with _$ProfilesDaoMixin {
  /// Creates the accessor.
  ProfilesDao(super.attachedDatabase);

  /// Inserts a new profile. Call inside the repository's transaction.
  Future<void> insertRow(ProfilesCompanion row) => into(profiles).insert(row);

  /// Writes the set fields of [row] to the profile [id].
  Future<bool> updateRow(String id, ProfilesCompanion row) async {
    final count = await (update(
      profiles,
    )..where((t) => t.id.equals(id))).write(row);
    return count > 0;
  }

  /// The profile [id], even when it is in the bin.
  Future<ProfileRow?> byId(String id) =>
      (select(profiles)..where((t) => t.id.equals(id))).getSingleOrNull();

  SimpleSelectStatement<$ProfilesTable, ProfileRow> _activeQuery() =>
      select(profiles)
        ..where((t) => t.deletedUtcMs.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.createdUtcMs)]);

  /// Watches the profiles that are not in the bin, oldest first.
  Stream<List<ProfileRow>> watchActive() => _activeQuery().watch();

  /// The profiles that are not in the bin, oldest first.
  Future<List<ProfileRow>> listActive() => _activeQuery().get();

  /// Whether a profile that is not in the bin already uses [nameNorm]
  /// (case and spacing ignored). [excludeId] skips the profile being edited.
  Future<bool> isNameTaken(String nameNorm, {String? excludeId}) async {
    final query = select(profiles)
      ..where(
        (t) =>
            t.nameNorm.equals(nameNorm) &
            t.deletedUtcMs.isNull() &
            (excludeId == null
                ? const Constant(true)
                : t.id.equals(excludeId).not()),
      );
    return (await query.get()).isNotEmpty;
  }

  /// Moves the profile to the bin (its records stay but are hidden).
  Future<void> softDelete(String id, int nowMs) =>
      (update(profiles)..where((t) => t.id.equals(id))).write(
        ProfilesCompanion(
          deletedUtcMs: Value(nowMs),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Takes the profile out of the bin.
  Future<void> restore(String id, int nowMs) =>
      (update(profiles)..where((t) => t.id.equals(id))).write(
        ProfilesCompanion(
          deletedUtcMs: const Value(null),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Erases the profile for good. Foreign keys cascade to all its records
  /// and attachments.
  Future<void> hardDelete(String id) =>
      (delete(profiles)..where((t) => t.id.equals(id))).go();
}
