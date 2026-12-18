import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/event_time_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../domain/food_entry.dart';
import '../providers.dart';
import 'food_texts.dart';

/// `/records/food`: the food and drink entries of the active profile, newest
/// first, with a "+" button; an empty list shows a hint and a primary button
/// (`03_UI_SCREENS.md` §2).
class FoodScreen extends ConsumerWidget {
  /// Creates the screen.
  const FoodScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final profileId = ref.watch(activeProfileIdProvider).value;
    final entries = profileId == null
        ? const AsyncData<List<FoodEntry>>([])
        : ref.watch(foodListProvider(profileId));
    return Scaffold(
      appBar: AppBar(title: Text(texts.records_food)),
      floatingActionButton: FloatingActionButton(
        tooltip: texts.food_addTooltip,
        onPressed: () => context.push('/records/food/new'),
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
                      Text(texts.food_empty, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context.push('/records/food/new'),
                        child: Text(texts.food_add),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: list.length,
                itemBuilder: (context, index) => _FoodTile(entry: list[index]),
              ),
      ),
    );
  }
}

class _FoodTile extends StatelessWidget {
  const _FoodTile({required this.entry});

  final FoodEntry entry;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final c = entry.content;
    final time = c.start ?? c.end;
    final category = c.category;
    final quantity = c.quantity;
    return ListTile(
      title: Text(foodTitle(texts, c)),
      subtitle: Wrap(
        spacing: 8,
        children: [
          if (time != null)
            EventTimeLabel(time)
          else
            EventTimeLabel.entered(entry.createdUtcMs),
          if (category != null) Text(foodCategoryText(texts, category)),
          if (quantity != null) Text(quantity),
        ],
      ),
      onTap: () => context.push('/records/food/${entry.id}'),
    );
  }
}
