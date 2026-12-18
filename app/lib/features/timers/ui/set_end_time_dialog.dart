import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/event_time.dart';
import '../../../core/security/security_providers.dart';
import '../../../core/time/time_input_rules.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/event_time_field.dart';
import '../../../l10n/app_localizations.dart';

/// Asks for an approximate end time for a timer that is still going (EC-TIMER-01,
/// `02_FEATURES.md` §8). Returns the chosen end, or `null` when cancelled.
Future<EventTime?> showSetEndTimeDialog(
  BuildContext context, {
  required EventTime start,
}) => showDialog<EventTime>(
  context: context,
  builder: (context) => _SetEndTimeDialog(start: start),
);

class _SetEndTimeDialog extends ConsumerStatefulWidget {
  const _SetEndTimeDialog({required this.start});

  final EventTime start;

  @override
  ConsumerState<_SetEndTimeDialog> createState() => _SetEndTimeDialogState();
}

class _SetEndTimeDialogState extends ConsumerState<_SetEndTimeDialog> {
  EventTime? _end;

  bool _valid(EventTime? end) {
    if (end == null) return false;
    final zone = ref.read(displayZoneProvider).value;
    final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    final today = zone?.localAt(nowMs).localDate;
    if (today != null && !TimeInputRules.isTimeAllowed(end, today)) {
      return false;
    }
    return EventTime.isValidRange(widget.start, end);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(texts.timer_setEndTitle),
      content: SingleChildScrollView(
        child: EventTimeField(
          label: texts.timer_endLabel,
          value: _end,
          notBefore: widget.start,
          onChanged: (value) => setState(() => _end = value),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.timer_cancel),
        ),
        FilledButton(
          onPressed: _valid(_end)
              ? () => Navigator.of(context).pop(_end)
              : null,
          child: Text(texts.timer_setEndSave),
        ),
      ],
    );
  }
}
