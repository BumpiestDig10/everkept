import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../attachments/domain/attachment_label.dart';
import '../../doctor_visits/domain/doctor_visit.dart';
import '../../timeline/domain/timeline_category.dart';
import '../../timeline/domain/timeline_length.dart';
import '../../timeline/domain/timeline_texts.dart';

/// Builds the start date, length and category controls.
typedef ExportControlsBuilder = Widget Function({
  required String startDate,
  required TimelineLength length,
  required Set<TimelineCategory> categories,
  required String zoneText,
  required VoidCallback onPickDate,
  required ValueChanged<TimelineLength> onLength,
  required void Function(TimelineCategory category, bool selected) onCategory,
});

/// What the export screen shares with other features' screens: the timeline's
/// controls and words, and the names the record screens use. They live in
/// those features' `ui/`, which this one may not import
/// (`04_ARCHITECTURE.md` §3 rule 6), so the router hands them in.
final class ExportWording {
  /// Creates the value.
  const ExportWording({
    required this.controls,
    required this.timelineTexts,
    required this.attachmentLabel,
    required this.visitText,
  });

  /// The "same window/category controls" as the timeline (`03` `/more/export`).
  final ExportControlsBuilder controls;

  /// The screens' timeline words.
  final TimelineTexts Function(AppLocalizations texts) timelineTexts;

  /// The shown name of an attachment label.
  final String Function(AppLocalizations texts, AttachmentLabel label)
  attachmentLabel;

  /// The short text of a doctor visit, as a medicine shows it.
  final String Function(AppLocalizations texts, DoctorVisitInput visit)
  visitText;
}
