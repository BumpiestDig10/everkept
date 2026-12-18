import 'package:drift/drift.dart';

/// The EventTime column group with the prefix `start_` (`05` §2.2).
mixin StartTimeColumns on Table {
  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  TextColumn get startKind => text().nullable()();

  /// Local calendar date `YYYY-MM-DD`.
  TextColumn get startLocalDate => text().nullable()();

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  IntColumn get startMinute => integer().nullable()();

  /// The time-of-day bucket key for `bucket`.
  TextColumn get startBucket => text().nullable()();

  /// The IANA zone the time was recorded in.
  TextColumn get startTzId => text().nullable()();

  /// The zone's UTC offset in minutes when recorded.
  IntColumn get startUtcOffsetMin => integer().nullable()();

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  IntColumn get startSortUtcMs => integer().nullable()();
}

/// The EventTime column group with the prefix `end_` (`05` §2.2).
mixin EndTimeColumns on Table {
  /// `approx` | `bucket` | `live` | `date_only`; NULL = time not set.
  TextColumn get endKind => text().nullable()();

  /// Local calendar date `YYYY-MM-DD`.
  TextColumn get endLocalDate => text().nullable()();

  /// Minutes after local midnight (0–1439) for `approx` and `live`.
  IntColumn get endMinute => integer().nullable()();

  /// The time-of-day bucket key for `bucket`.
  TextColumn get endBucket => text().nullable()();

  /// The IANA zone the time was recorded in.
  TextColumn get endTzId => text().nullable()();

  /// The zone's UTC offset in minutes when recorded.
  IntColumn get endUtcOffsetMin => integer().nullable()();

  /// The ordering instant in UTC ms; NULL for `date_only` and not set.
  IntColumn get endSortUtcMs => integer().nullable()();
}

/// The system timestamps of a primary entity (`05` §1).
mixin LifecycleColumns on Table {
  /// When the row was created (UTC ms).
  IntColumn get createdUtcMs => integer()();

  /// When the row was last changed (UTC ms).
  IntColumn get updatedUtcMs => integer()();

  /// When the row was moved to the bin (UTC ms); NULL = not deleted.
  IntColumn get deletedUtcMs => integer().nullable()();
}
