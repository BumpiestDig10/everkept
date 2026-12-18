/// The record categories of the timeline filter (`02_FEATURES.md` §12): one
/// chip each, all ticked by default.
enum TimelineCategory {
  /// Doctor visits.
  doctorVisits,

  /// Medicine doses (the courses themselves are not timeline events).
  medicines,

  /// Food and drink.
  food,

  /// Activities.
  activities,

  /// Symptoms, with their remedy, relief and custom-section entries.
  symptoms;

  /// Every category: the default selection.
  static Set<TimelineCategory> get all => {...TimelineCategory.values};
}
