import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/attachments/ui/attachment_label_texts.dart';
import '../features/export_pdf/ui/export_screen.dart';
import '../features/export_pdf/ui/export_wording.dart';
import '../features/medicines/ui/medicine_texts.dart';
import '../features/timeline/domain/timeline_category.dart';
import '../features/timeline/domain/timeline_length.dart';
import '../features/timeline/ui/arb_timeline_texts.dart';
import '../features/timeline/ui/timeline_controls.dart';

/// The PDF export route (Phase 7). It is put together here, not in
/// `router.dart`, to keep that file under 400 lines (C-11, owner Q-62).
List<RouteBase> exportRoutes() => <RouteBase>[
  GoRoute(
    path: '/more/export',
    builder: (context, state) => _export(state.uri.queryParameters),
  ),
];

/// The export screen, filled in from the timeline's query parameters (`start`,
/// `length`, `categories`). Put together here because it shares the
/// timeline's controls and other screens' words, which feature folders may not
/// import from each other.
Widget _export(Map<String, String> query) {
  final days = int.tryParse(query['length'] ?? '');
  final names = query['categories']?.split(',');
  final start = query['start'];
  return ExportScreen(
    wording: const ExportWording(
      controls: TimelineControls.new,
      timelineTexts: ArbTimelineTexts.new,
      attachmentLabel: attachmentLabelText,
      visitText: visitChoiceText,
    ),
    initialStart: start != null && DateTime.tryParse(start) != null
        ? start
        : null,
    initialLength: TimelineLength.values
        .where((length) => length.days == days)
        .firstOrNull,
    initialCategories: names == null
        ? null
        : {
            for (final category in TimelineCategory.values)
              if (names.contains(category.name)) category,
          },
  );
}
