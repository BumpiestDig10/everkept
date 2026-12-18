import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// The Records tab: one tile per record type with its count. The lists come
/// in Phase 5, so a tile opens the "coming soon" screen until then.
class RecordsTab extends ConsumerWidget {
  /// Creates the tab.
  const RecordsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final counts = ref.watch(recordCountsProvider);
    Widget tile(
      IconData icon,
      String title,
      int count, {
      String route = '/coming-soon',
    }) => Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Text(
          '$count',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        onTap: () => context.push(route),
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        tile(
          Icons.local_hospital_outlined,
          texts.records_visits,
          counts.visits,
          route: '/records/visits',
        ),
        tile(
          Icons.medication_outlined,
          texts.records_medicines,
          counts.medicines,
          route: '/records/medicines',
        ),
        tile(
          Icons.restaurant_outlined,
          texts.records_food,
          counts.food,
          route: '/records/food',
        ),
        tile(
          Icons.directions_run,
          texts.records_activities,
          counts.activities,
          route: '/records/activities',
        ),
        tile(
          Icons.healing_outlined,
          texts.records_symptoms,
          counts.symptoms,
          route: '/records/symptoms',
        ),
      ],
    );
  }
}
