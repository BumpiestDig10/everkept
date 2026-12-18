import 'package:drift/drift.dart';

import '../app_database.dart';

/// Rows that count as present (`05` §4): the row is not in the bin and its
/// profile is not deleted.
Expression<bool> visibleRow(
  AppDatabase db,
  Expression<String> profileId,
  Expression<int> deletedUtcMs,
) {
  final liveProfiles = db.selectOnly(db.profiles)
    ..addColumns([db.profiles.id])
    ..where(db.profiles.deletedUtcMs.isNull());
  return deletedUtcMs.isNull() & profileId.isInQuery(liveProfiles);
}

/// A window `[fromUtcMs, toUtcMs]` of instants and `[fromDate, toDate]` of
/// stored dates (`YYYY-MM-DD`), used to load timeline candidates in SQL
/// (C-09). It is a superset: the timeline builder places records exactly.
///
/// A record is a candidate when a start or end instant falls in the window,
/// when it spans the whole window, when a stored date falls in the date
/// range (date-only times), or when it has no time at all and was created in
/// the window. The end columns are `null` for tables without an end time.
Expression<bool> inWindow({
  required int fromUtcMs,
  required int toUtcMs,
  required String fromDate,
  required String toDate,
  required Expression<int> startSort,
  required Expression<String> startKind,
  required Expression<String> startDate,
  required Expression<int> createdUtcMs,
  Expression<int>? endSort,
  Expression<String>? endKind,
  Expression<String>? endDate,
}) {
  var result =
      startSort.isBetweenValues(fromUtcMs, toUtcMs) |
      startDate.isBetweenValues(fromDate, toDate);
  if (endSort != null && endDate != null && endKind != null) {
    result =
        result |
        endSort.isBetweenValues(fromUtcMs, toUtcMs) |
        endDate.isBetweenValues(fromDate, toDate) |
        (startSort.isSmallerThanValue(fromUtcMs) &
            endSort.isBiggerThanValue(toUtcMs));
    final untimed = startKind.isNull() & endKind.isNull();
    return result |
        (untimed & createdUtcMs.isBetweenValues(fromUtcMs, toUtcMs));
  }
  return result |
      (startKind.isNull() & createdUtcMs.isBetweenValues(fromUtcMs, toUtcMs));
}
