import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/core_tables.dart';

part 'settings_dao.g.dart';

/// Queries for `settings` (`05` §2.11).
@DriftAccessor(tables: [Settings])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  /// Creates the accessor.
  SettingsDao(super.attachedDatabase);

  /// The value of [key], or `null` when it is not set.
  Future<String?> get(String key) async {
    final row = await (select(
      settings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Watches the value of [key].
  Stream<String?> watch(String key) => (select(
    settings,
  )..where((t) => t.key.equals(key))).watchSingleOrNull().map((r) => r?.value);

  /// Sets [key] to [value], replacing any old value.
  Future<void> set(String key, String value) => into(settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  /// Removes [key].
  Future<void> remove(String key) =>
      (delete(settings)..where((t) => t.key.equals(key))).go();
}
