import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../domain/activity.dart';
import '../providers.dart';
import 'activity_texts.dart';

/// `/records/activities`: the activities of the active profile, newest first,
/// with a "+" button; an empty list shows a hint and a primary button
/// (`03_UI_SCREENS.md` §2).
class ActivitiesScreen extends ConsumerWidget {
  /// Creates the screen.
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final profileId = ref.watch(activeProfileIdProvider).value;
    final entries = profileId == null
        ? const AsyncData<List<ActivityEntry>>([])
        : ref.watch(activityListProvider(profileId));
    return Scaffold(
      appBar: AppBar(title: Text(texts.records_activities)),
      floatingActionButton: FloatingActionButton(
        tooltip: texts.activities_addTooltip,
        onPressed: () => context.push('/records/activities/new'),
        child: const Icon(Icons.add),
      ),
      body: entries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(texts.error_generic)),
        data: (list) => list.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(texts.activities_empty, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () =>
                            context.push('/records/activities/new'),
                        child: Text(texts.activities_add),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: list.length,
                itemBuilder: (context, index) =>
                    _ActivityTile(entry: list[index]),
              ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.entry});

  final ActivityEntry entry;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final c = entry.content;
    final time = c.start ?? c.end;
    return ListTile(
      title: Text(activityTitle(texts, c)),
      subtitle: Wrap(
        spacing: 8,
        children: [
          if (time != null)
            EventTimeLabel(time)
          else
            EventTimeLabel.entered(entry.createdUtcMs),
          if (c.isOngoing) Text(texts.activity_ongoing),
        ],
      ),
      onTap: () => context.push('/records/activities/${entry.id}'),
    );
  }
}
