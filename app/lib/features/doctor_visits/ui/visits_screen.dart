import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../domain/doctor_visit.dart';
import '../providers.dart';
import 'visit_texts.dart';

/// `/records/visits`: the visits of the active profile, newest first, with a
/// "+" button; an empty list shows a hint and a primary button
/// (`03_UI_SCREENS.md` §2).
class VisitsScreen extends ConsumerWidget {
  /// Creates the screen.
  const VisitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final profileId = ref.watch(activeProfileIdProvider).value;
    final visits = profileId == null
        ? const AsyncData<List<DoctorVisit>>([])
        : ref.watch(visitListProvider(profileId));
    return Scaffold(
      appBar: AppBar(title: Text(texts.records_visits)),
      floatingActionButton: FloatingActionButton(
        tooltip: texts.visits_addTooltip,
        onPressed: () => context.push('/records/visits/new'),
        child: const Icon(Icons.add),
      ),
      body: visits.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(texts.error_generic)),
        data: (list) => list.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(texts.visits_empty, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context.push('/records/visits/new'),
                        child: Text(texts.visits_add),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: list.length,
                itemBuilder: (context, index) => _VisitTile(visit: list[index]),
              ),
      ),
    );
  }
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({required this.visit});

  final DoctorVisit visit;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final c = visit.content;
    final time = c.start ?? c.end;
    final reason = c.reasonType;
    return ListTile(
      title: Text(visitTitle(texts, c)),
      subtitle: Wrap(
        spacing: 8,
        children: [
          if (time != null)
            EventTimeLabel(time)
          else
            EventTimeLabel.entered(visit.createdUtcMs),
          if (reason != null &&
              (c.hospitalName != null || c.doctorName != null))
            Text(visitReasonText(texts, reason)),
        ],
      ),
      onTap: () => context.push('/records/visits/${visit.id}'),
    );
  }
}
