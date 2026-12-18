import '../../../core/db/app_database.dart';

/// Reads and writes the encrypted onboarding flag.
abstract interface class OnboardingRepository {
  /// Watches whether onboarding is done (`onboarding_done` = `1`).
  Stream<bool> watchDone();

  /// Marks onboarding as done: the lock offer was answered.
  Future<void> markDone();
}

/// The drift implementation: the flag lives in the `settings` table.
class DriftOnboardingRepository implements OnboardingRepository {
  /// Creates the repository on [_db].
  DriftOnboardingRepository(this._db);

  static const String _key = 'onboarding_done';

  final AppDatabase _db;

  @override
  Stream<bool> watchDone() =>
      _db.settingsDao.watch(_key).map((value) => value == '1');

  @override
  Future<void> markDone() => _db.settingsDao.set(_key, '1');
}
