import '../../../core/time/event_time.dart';

/// One line of a comparison panel.
final class CompareLine {
  /// A line with a text, a time or a creation instant. [signature] decides
  /// whether two lines differ; it is the shown value unless given.
  CompareLine(
    this.label, {
    this.text,
    this.time,
    this.createdUtcMs,
    String? signature,
  }) : signature =
           signature ??
           text ??
           (time == null
               ? '$createdUtcMs'
               : '${time.kind.key}|${time.localDate}|${time.minute}|'
                     '${time.bucket?.key}|${time.tzId}');

  /// What the line is.
  final String label;

  /// Its value as text.
  final String? text;

  /// Its value as a time, shown by `EventTimeLabel`.
  final EventTime? time;

  /// The creation instant of an untimed record.
  final int? createdUtcMs;

  /// The value that is compared.
  final String signature;
}

/// The positions in [mine] whose line has no equal line in [theirs].
Set<int> differingLines(List<CompareLine> mine, List<CompareLine> theirs) {
  final other = [for (final l in theirs) '${l.label}\u0000${l.signature}'];
  return {
    for (final (i, line) in mine.indexed)
      if (!other.remove('${line.label}\u0000${line.signature}')) i,
  };
}
