import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/time_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../domain/medicine.dart';
import '../providers.dart';
import 'doses_tab.dart';
import 'medicine_texts.dart';

/// `/records/medicines`: two tabs, "Medicines" (the courses of the active
/// profile, newest first) and "Doses" (the dose log), with a "+" button that
/// depends on the tab (`03_UI_SCREENS.md` §2). An empty list shows a hint and
/// a primary button.
class MedicinesScreen extends ConsumerWidget {
  /// Creates the screen.
  const MedicinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) {
          final controller = DefaultTabController.of(context);
          return Scaffold(
            appBar: AppBar(
              title: Text(texts.records_medicines),
              bottom: TabBar(
                tabs: [
                  Tab(text: texts.medicines_tabMedicines),
                  Tab(text: texts.medicines_tabDoses),
                ],
              ),
            ),
            floatingActionButton: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => controller.index == 0
                  ? FloatingActionButton(
                      tooltip: texts.medicines_addTooltip,
                      onPressed: () => context.push('/records/medicines/new'),
                      child: const Icon(Icons.add),
                    )
                  : FloatingActionButton(
                      tooltip: texts.doses_addTooltip,
                      onPressed: () => context.push('/records/doses/new'),
                      child: const Icon(Icons.add),
                    ),
            ),
            body: const TabBarView(children: [_MedicineList(), DosesTab()]),
          );
        },
      ),
    );
  }
}

class _MedicineList extends ConsumerWidget {
  const _MedicineList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final profileId = ref.watch(activeProfileIdProvider).value;
    final medicines = profileId == null
        ? const AsyncData<List<Medicine>>([])
        : ref.watch(medicineListProvider(profileId));
    final use24Hour = ref.watch(use24HourProvider).value ?? false;
    return medicines.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(child: Text(texts.error_generic)),
      data: (list) => list.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(texts.medicines_empty, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push('/records/medicines/new'),
                      child: Text(texts.medicines_add),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final m = list[index];
                final c = m.content;
                return ListTile(
                  title: Text(medicineTitle(texts, c)),
                  subtitle: Text(
                    [
                      medicineStatusText(texts, c.status),
                      if (c.form != null) medicineFormText(texts, c.form!),
                      if (c.schedule.isNotEmpty)
                        scheduleRowText(
                          texts,
                          c.schedule.first,
                          use24Hour: use24Hour,
                        ),
                    ].join(' · '),
                  ),
                  onTap: () => context.push('/records/medicines/${m.id}'),
                );
              },
            ),
    );
  }
}
