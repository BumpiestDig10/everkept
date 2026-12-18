import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/local_date.dart';
import '../../../l10n/app_localizations.dart';

/// A course start or end date (`02_FEATURES.md` §5): a tappable row with the
/// date or "Not set", a date picker that also allows future dates, and a
/// button that clears it.
class CourseDateField extends StatelessWidget {
  /// Creates the field. [value] is `YYYY-MM-DD` or `null`; [today] is the
  /// date the picker opens on when nothing is set.
  const CourseDateField({
    super.key,
    required this.label,
    required this.value,
    required this.today,
    required this.onChanged,
    this.errorText,
  });

  /// The name of the field.
  final String label;

  /// The date, or `null` for "Not set".
  final String? value;

  /// Today's date (`YYYY-MM-DD`).
  final String today;

  /// Called with the new date, or `null` when it was cleared.
  final ValueChanged<String?> onChanged;

  /// An error shown under the row, or `null`.
  final String? errorText;

  static DateTime _date(String v) => DateTime(
    int.parse(v.substring(0, 4)),
    int.parse(v.substring(5, 7)),
    int.parse(v.substring(8, 10)),
  );

  Future<void> _pick(BuildContext context) async {
    final current = value != null && LocalDate.isValid(value!) ? value! : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date(current),
      firstDate: DateTime(1900),
      lastDate: _date(LocalDate.addDays(today, 3650)),
    );
    if (picked == null) return;
    onChanged(LocalDate.format(picked.year, picked.month, picked.day));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final v = value;
    final shown = v != null && LocalDate.isValid(v)
        ? DateFormat('d MMM yyyy').format(_date(v))
        : texts.medicineForm_dateNotSet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          subtitle: Text(shown),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (v != null)
                IconButton(
                  tooltip: texts.medicineForm_clearDate,
                  icon: const Icon(Icons.close),
                  onPressed: () => onChanged(null),
                ),
              const Icon(Icons.calendar_today_outlined),
            ],
          ),
          onTap: () => _pick(context),
        ),
        if (errorText != null)
          Text(
            errorText!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
