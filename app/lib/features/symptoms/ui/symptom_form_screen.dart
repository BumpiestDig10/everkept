import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'symptom_form.dart';

/// `/records/symptoms/new` and `/records/symptoms/:id/edit`: the symptom form
/// (`02_FEATURES.md` §9). No field is required (D-40). Save is in the app bar,
/// leaving with unsaved changes asks "Discard changes?".
class SymptomFormScreen extends ConsumerWidget {
  /// Creates the form; [symptomId] is set when an existing symptom is edited.
  const SymptomFormScreen({super.key, this.symptomId});

  /// The symptom being edited, or `null` for a new one.
  final String? symptomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = symptomId;
    if (id == null) return const SymptomForm();
    final record = ref.watch(symptomByIdProvider(id));
    final files = ref.watch(symptomAttachmentsProvider(id));
    final texts = AppLocalizations.of(context);
    final loaded = record.value;
    if (record.hasValue && loaded == null) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.symptomForm_titleEdit)),
        body: Center(child: Text(texts.symptomDetail_missing)),
      );
    }
    if (loaded == null || !files.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(texts.symptomForm_titleEdit)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return SymptomForm(
      key: ValueKey(id),
      initial: loaded,
      savedAttachments: files.requireValue,
    );
  }
}
