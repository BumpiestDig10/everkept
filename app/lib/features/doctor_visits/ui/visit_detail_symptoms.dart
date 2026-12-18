import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../symptoms/domain/symptom.dart';
import '../../symptoms/providers.dart';

/// The "Linked symptoms" section of a visit's detail screen (PD-29, owner
/// Q-39): each linked symptom by its date and what was noticed; a tap opens
/// it. A linked symptom in Recently deleted shows as "A symptom in Recently
/// deleted" and does not open (Q-42). Nothing is shown when no symptom is
/// linked.
class VisitLinkedSymptoms extends ConsumerWidget {
  /// Creates the section for the linked [symptomIds] of a visit of
  /// [profileId].
  const VisitLinkedSymptoms({
    super.key,
    required this.profileId,
    required this.symptomIds,
  });

  /// The profile of the visit.
  final String profileId;

  /// The ids of the linked symptoms.
  final List<String> symptomIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (symptomIds.isEmpty) return const SizedBox.shrink();
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = ref.watch(symptomListProvider(profileId));
    if (!list.hasValue) return const SizedBox.shrink();
    final byId = {for (final s in list.requireValue) s.id: s};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.visitDetail_linkedSymptoms,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final id in symptomIds)
          if (byId[id] case final SymptomRecord s)
            InkWell(
              onTap: () => context.push('/records/symptoms/${s.id}'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (s.content.start != null || s.content.end != null)
                        EventTimeLabel(s.content.start ?? s.content.end)
                      else
                        EventTimeLabel.entered(s.createdUtcMs),
                      Text(s.content.description ?? texts.symptom_notSpecified),
                    ],
                  ),
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(texts.link_symptomInBin),
              ),
            ),
        const SizedBox(height: 16),
      ],
    );
  }
}
