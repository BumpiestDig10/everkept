import 'package:material_ui/material_ui.dart';

import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import 'compare_line.dart';

/// One side of a comparison: its title, the lines, with the differing ones
/// highlighted, and the buttons under them.
class ComparePanel extends StatelessWidget {
  /// Creates the panel.
  const ComparePanel({
    super.key,
    required this.title,
    required this.lines,
    required this.differing,
    required this.actions,
  });

  /// "On this phone" or "From backup file".
  final String title;

  /// The lines to show.
  final List<CompareLine> lines;

  /// The positions in [lines] that differ from the other side.
  final Set<int> differing;

  /// The buttons.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final (i, line) in lines.indexed)
              Container(
                key: differing.contains(i) ? ValueKey('differs $i') : null,
                color: differing.contains(i)
                    ? theme.colorScheme.tertiaryContainer
                    : null,
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The colour is not the only sign of a difference.
                    Text(
                      differing.contains(i)
                          ? texts.restore_differs(line.label)
                          : line.label,
                      style: theme.textTheme.labelMedium,
                    ),
                    if (line.time != null)
                      EventTimeLabel(line.time)
                    else if (line.createdUtcMs != null)
                      EventTimeLabel.entered(line.createdUtcMs)
                    else
                      Text(line.text ?? ''),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            ...actions,
          ],
        ),
      ),
    );
  }
}
