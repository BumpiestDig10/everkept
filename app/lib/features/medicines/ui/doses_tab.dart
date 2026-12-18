import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../domain/dose.dart';
import '../providers.dart';
import 'dose_texts.dart';

/// The "Doses" tab of `/records/medicines`: the dose log of the active
/// profile, newest first (`03_UI_SCREENS.md` §2). An empty list shows a hint
/// and a primary button.
class DosesTab extends ConsumerWidget {
  /// Creates the tab.
  const DosesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final profileId = ref.watch(activeProfileIdProvider).value;
    final doses = profileId == null
        ? const AsyncData<List<Dose>>([])
        : ref.watch(doseListProvider(profileId));
    return doses.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(child: Text(texts.error_generic)),
      data: (list) => list.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(texts.doses_empty, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push('/records/doses/new'),
                      child: Text(texts.doses_add),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final dose = list[index];
                final start = dose.content.start;
                return ListTile(
                  title: Text(doseTitle(texts, dose)),
                  subtitle: start == null
                      ? EventTimeLabel.entered(dose.createdUtcMs)
                      : EventTimeLabel(start),
                  onTap: () => context.push('/records/doses/${dose.id}'),
                );
              },
            ),
    );
  }
}
