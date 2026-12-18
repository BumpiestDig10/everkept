import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/time/time_providers.dart';
import '../activities/providers.dart';
import '../doctor_visits/providers.dart';
import '../food/providers.dart';
import '../medicines/providers.dart';
import '../symptoms/providers.dart';
import 'data/timeline_query.dart';
import 'domain/timeline_category.dart';
import 'domain/timeline_item.dart';
import 'domain/timeline_texts.dart';

/// The query that loads and builds a timeline.
final timelineQueryProvider = Provider<TimelineQuery>(
  (ref) => TimelineQuery(
    ref.watch(databaseProvider),
    visits: ref.watch(doctorVisitsRepositoryProvider),
    doses: ref.watch(dosesRepositoryProvider),
    food: ref.watch(foodRepositoryProvider),
    activities: ref.watch(activitiesRepositoryProvider),
    symptoms: ref.watch(symptomsRepositoryProvider),
  ),
);

/// Counts up when any record table the timeline reads changes.
final timelineChangesProvider = StreamProvider<int>(
  (ref) => ref.watch(timelineQueryProvider).changes(),
);

/// What one timeline is built from; two equal values share one build.
final class TimelineParams {
  /// Creates the parameters.
  const TimelineParams({
    required this.profileId,
    required this.startDate,
    required this.lengthDays,
    required this.categories,
    required this.texts,
  });

  /// The profile whose records are shown.
  final String profileId;

  /// The first date, `YYYY-MM-DD`, in the display zone.
  final String startDate;

  /// The number of days (1, 7 or 30).
  final int lengthDays;

  /// The ticked categories.
  final Set<TimelineCategory> categories;

  /// The words of the lines.
  final TimelineTexts texts;

  @override
  bool operator ==(Object other) =>
      other is TimelineParams &&
      other.profileId == profileId &&
      other.startDate == startDate &&
      other.lengthDays == lengthDays &&
      other.texts == texts &&
      setEquals(other.categories, categories);

  @override
  int get hashCode => Object.hash(
    profileId,
    startDate,
    lengthDays,
    texts,
    Object.hashAllUnordered(categories),
  );
}

/// The timeline of [TimelineParams]: built again when a record changes, the
/// display zone changes or the 12/24-hour setting changes.
final timelineProvider = FutureProvider.autoDispose
    .family<Timeline, TimelineParams>((ref, params) async {
      ref.watch(timelineChangesProvider);
      final zone = await ref.watch(displayZoneProvider.future);
      final use24Hour = ref.watch(use24HourProvider).value ?? false;
      return ref
          .watch(timelineQueryProvider)
          .run(
            profileId: params.profileId,
            startDate: params.startDate,
            lengthDays: params.lengthDays,
            categories: params.categories,
            displayZone: zone,
            texts: params.texts,
            use24Hour: use24Hour,
          );
    });
