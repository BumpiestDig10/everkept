import '../../l10n/app_localizations.dart';
import '../time/time_bucket.dart';
import '../time/time_format.dart';

/// The words of the time labels, from the ARB file (`TimeLabelTexts` of
/// `core/time/time_format.dart`).
class ArbTimeLabelTexts implements TimeLabelTexts {
  /// Creates the texts from [_texts].
  const ArbTimeLabelTexts(this._texts);

  final AppLocalizations _texts;

  @override
  String bucketName(TimeBucket bucket) => switch (bucket) {
    TimeBucket.lateNight => _texts.time_bucketLateNight,
    TimeBucket.earlyMorning => _texts.time_bucketEarlyMorning,
    TimeBucket.morning => _texts.time_bucketMorning,
    TimeBucket.afternoon => _texts.time_bucketAfternoon,
    TimeBucket.evening => _texts.time_bucketEvening,
    TimeBucket.night => _texts.time_bucketNight,
  };

  @override
  String sometimeIn(String bucketName) => _texts.time_sometimeIn(bucketName);

  @override
  String sometimeBetween(String from, String to) =>
      _texts.time_sometimeBetween(from, to);

  @override
  String get timeNotKnown => _texts.time_notKnown;

  @override
  String entered(String time) => _texts.time_entered(time);
}
