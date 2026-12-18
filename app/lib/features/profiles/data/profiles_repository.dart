import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/norm.dart';
import '../../../core/time/clock.dart';
import '../../reminders/data/reminder_scheduler.dart';
import '../domain/profile_rules.dart';

/// How saving a profile ended.
enum ProfileSaveOutcome {
  /// The profile was saved.
  saved,

  /// Another profile that is not in the bin already has this name.
  nameTaken,
}

/// The result of creating or updating a profile.
final class ProfileSaveResult {
  /// Creates a result; [id] is set when the profile was saved.
  const ProfileSaveResult(this.outcome, [this.id]);

  /// How it ended.
  final ProfileSaveOutcome outcome;

  /// The id of the saved profile.
  final String? id;
}

/// Reads and writes profiles and the active-profile setting.
abstract interface class ProfilesRepository {
  /// Watches the profiles that are not in the bin, oldest first.
  Stream<List<Profile>> watchActive();

  /// Watches the id of the active profile, or null when none is left.
  Stream<String?> watchActiveId();

  /// The profile [id], or null when it does not exist or is in the bin.
  Future<Profile?> byId(String id);

  /// Creates a profile. The new profile becomes the active one when there is
  /// no active profile yet.
  Future<ProfileSaveResult> create(ProfileInput input);

  /// Changes the profile [id].
  Future<ProfileSaveResult> update(String id, ProfileInput input);

  /// Makes [id] the active profile.
  Future<void> setActive(String id);

  /// Moves the profile to the bin. When it was the active one, the oldest
  /// remaining profile becomes active; none left means no active profile.
  Future<void> softDelete(String id);
}

/// The drift implementation of [ProfilesRepository].
class DriftProfilesRepository implements ProfilesRepository {
  /// Creates the repository on [_db]; [_clock] stamps the rows.
  DriftProfilesRepository(this._db, this._clock);

  static const String _activeKey = 'active_profile_id';

  final AppDatabase _db;
  final Clock _clock;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  static Profile _toProfile(ProfileRow row) => Profile(
    id: row.id,
    name: row.name,
    dateOfBirth: row.dateOfBirth,
    doctorNotes: row.doctorNotes,
  );

  @override
  Stream<List<Profile>> watchActive() => _db.profilesDao.watchActive().map(
    (rows) => [for (final row in rows) _toProfile(row)],
  );

  // The SQL text is this stream's own and names the tables it reads: drift
  // shares one live stream per SQL text and keeps the table list of the first
  // one registered, so a bare `SELECT 1` could silence this stream (C-20).
  @override
  Stream<String?> watchActiveId() => _db
      .customSelect(
        'SELECT p.id, p.deleted_utc_ms, '
        '(SELECT s.value FROM settings s WHERE s.key = ?) AS active_value '
        'FROM profiles p',
        variables: [Variable.withString(_activeKey)],
        readsFrom: {_db.settings, _db.profiles},
      )
      .watch()
      .asyncMap((_) => _resolveActiveId());

  // The stored id when that profile still exists; otherwise the oldest
  // remaining profile (for example after a restore from the bin).
  Future<String?> _resolveActiveId() async {
    final stored = await _db.settingsDao.get(_activeKey);
    if (stored != null) {
      final row = await _db.profilesDao.byId(stored);
      if (row != null && row.deletedUtcMs == null) return stored;
    }
    final all = await _db.profilesDao.listActive();
    return all.isEmpty ? null : all.first.id;
  }

  @override
  Future<Profile?> byId(String id) async {
    final row = await _db.profilesDao.byId(id);
    if (row == null || row.deletedUtcMs != null) return null;
    return _toProfile(row);
  }

  @override
  Future<ProfileSaveResult> create(ProfileInput input) =>
      _db.transaction(() async {
        final norm = normalize(input.name);
        if (await _db.profilesDao.isNameTaken(norm)) {
          return const ProfileSaveResult(ProfileSaveOutcome.nameTaken);
        }
        final id = const Uuid().v4();
        final now = _nowMs;
        await _db.profilesDao.insertRow(
          ProfilesCompanion.insert(
            id: id,
            name: input.name,
            nameNorm: norm,
            dateOfBirth: Value(input.dateOfBirth),
            doctorNotes: Value(input.doctorNotes),
            createdUtcMs: now,
            updatedUtcMs: now,
          ),
        );
        final stored = await _db.settingsDao.get(_activeKey);
        final current = stored == null
            ? null
            : await _db.profilesDao.byId(stored);
        if (current == null || current.deletedUtcMs != null) {
          await _db.settingsDao.set(_activeKey, id);
        }
        return ProfileSaveResult(ProfileSaveOutcome.saved, id);
      });

  @override
  Future<ProfileSaveResult> update(String id, ProfileInput input) =>
      _db.transaction(() async {
        final norm = normalize(input.name);
        if (await _db.profilesDao.isNameTaken(norm, excludeId: id)) {
          return const ProfileSaveResult(ProfileSaveOutcome.nameTaken);
        }
        await _db.profilesDao.updateRow(
          id,
          ProfilesCompanion(
            name: Value(input.name),
            nameNorm: Value(norm),
            dateOfBirth: Value(input.dateOfBirth),
            doctorNotes: Value(input.doctorNotes),
            updatedUtcMs: Value(_nowMs),
          ),
        );
        return ProfileSaveResult(ProfileSaveOutcome.saved, id);
      });

  @override
  Future<void> setActive(String id) => _db.settingsDao.set(_activeKey, id);

  @override
  Future<void> softDelete(String id) => _db.transaction(() async {
    final now = _nowMs;
    await _db.profilesDao.softDelete(id, now);
    // Its reminders are switched off with it (EC-NOT-06, P9-T7).
    await ReminderScheduler.onOwnerDeleted(_db, ReminderOwner.profile, id, now);
    final stored = await _db.settingsDao.get(_activeKey);
    if (stored != id) return;
    final remaining = await _db.profilesDao.listActive();
    if (remaining.isEmpty) {
      await _db.settingsDao.remove(_activeKey);
    } else {
      await _db.settingsDao.set(_activeKey, remaining.first.id);
    }
  });
}
