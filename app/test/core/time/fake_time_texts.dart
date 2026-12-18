import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/time_format.dart';

/// Plain English texts for the time label tests.
class FakeTimeTexts implements TimeLabelTexts {
  /// Creates the fake texts.
  const FakeTimeTexts();

  @override
  String bucketName(TimeBucket bucket) => switch (bucket) {
    TimeBucket.lateNight => 'late night',
    TimeBucket.earlyMorning => 'early morning',
    TimeBucket.morning => 'morning',
    TimeBucket.afternoon => 'afternoon',
    TimeBucket.evening => 'evening',
    TimeBucket.night => 'night',
  };

  @override
  String sometimeIn(String bucketName) => 'sometime in the $bucketName';

  @override
  String sometimeBetween(String from, String to) =>
      'sometime between $from and $to';

  @override
  String get timeNotKnown => 'time not known';

  @override
  String entered(String time) => 'Recorded at $time';
}
