import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../domain/symptom.dart';
import '../providers.dart';
import 'symptom_status_chip.dart';
import 'symptom_texts.dart';

/// `/records/symptoms`: the symptoms of the active profile, newest first,
/// with a "+" button; an empty list shows a hint and a primary button
/// (`03_UI_SCREENS.md` §2).
class SymptomsScreen extends ConsumerWidget {
  /// Creates the screen.
  const SymptomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final profileId = ref.watch(activeProfileIdProvider).value;
    final records = profileId == null
        ? const AsyncData<List<SymptomRecord>>([])
        : ref.watch(symptomListProvider(profileId));
    return Scaffold(
      appBar: AppBar(title: Text(texts.records_symptoms)),
      floatingActionButton: FloatingActionButton(
        tooltip: texts.symptoms_addTooltip,
        onPressed: () => context.push('/records/symptoms/new'),
        child: const Icon(Icons.add),
      ),
      body: records.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(texts.error_generic)),
        data: (list) => list.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(texts.symptoms_empty, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context.push('/records/symptoms/new'),
                        child: Text(texts.symptoms_add),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: list.length,
                itemBuilder: (context, index) =>
                    _SymptomTile(record: list[index]),
              ),
      ),
    );
  }
}

class _SymptomTile extends StatelessWidget {
  const _SymptomTile({required this.record});

  final SymptomRecord record;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final c = record.content;
    final time = c.start ?? c.end;
    return ListTile(
      title: Text(symptomTitle(texts, c)),
      subtitle: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (time != null)
            EventTimeLabel(time)
          else
            EventTimeLabel.entered(record.createdUtcMs),
          SymptomStatusChip(symptom: c),
        ],
      ),
      onTap: () => context.push('/records/symptoms/${record.id}'),
    );
  }
}
