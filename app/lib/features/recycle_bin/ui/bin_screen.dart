import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/time/time_providers.dart';
import '../../../core/ui/confirm_delete_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../profiles/providers.dart';
import '../../activities/domain/activity_conflicts.dart';
import '../domain/bin_entry.dart';
import '../providers.dart';
import 'bin_conflict_dialog.dart';
import 'bin_new_name_dialog.dart';

/// `/more/bin`: "Recently deleted" (D-28). Items are grouped by profile; each
/// has [Restore] and [Erase now]; the app bar has [Empty bin]. Items are
/// erased for good after 7 days (PD-22).
class BinScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const BinScreen({super.key});

  @override
  ConsumerState<BinScreen> createState() => _BinScreenState();
}

class _BinScreenState extends ConsumerState<BinScreen> {
  bool _busy = false;

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() action) async {
    final failed = AppLocalizations.of(context).error_generic;
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      Log.e('bin', 'E-GEN-901', error);
      if (mounted) _say(failed);
    } finally {
      ref.invalidate(binEntriesProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore(BinEntry entry, {String? newName}) async {
    // A refused activity restore is told after the busy state ends, so the
    // spinner is not running behind the dialog (owner, Q-50).
    Exception? refused;
    await _run(() async {
      final texts = AppLocalizations.of(context);
      final router = GoRouter.of(context);
      final noProfileBefore =
          ref.read(profilesProvider).value?.isEmpty ?? false;
      final BinRestoreResult result;
      try {
        result = await ref
            .read(binRepositoryProvider)
            .restore(entry, newName: newName);
      } on ActivityAlreadyRunning catch (e) {
        refused = e;
        return;
      } on DuplicateActivity catch (e) {
        refused = e;
        return;
      }
      if (!mounted) return;
      switch (result) {
        case BinRestoreResult.restored:
          // Restoring the only profile that is left to restore makes it active
          // and goes home (owner, Q-29).
          if (entry.kind == BinKind.profile && noProfileBefore) {
            router.go('/home');
          } else {
            _say(texts.bin_restored);
          }
        case BinRestoreResult.nameClash:
          final name = await BinNewNameDialog.show(context, entry.profileName);
          if (name != null && mounted) {
            // Try again with the new name (it may clash too).
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _restore(entry, newName: name);
            });
          }
        case BinRestoreResult.profileDeleted:
          _say(texts.bin_restoreProfileFirst);
        case BinRestoreResult.notFound:
          _say(texts.bin_gone);
      }
    });
    if (refused != null && mounted) await showBinConflict(context, refused!);
  }

  Future<void> _erase(BinEntry entry) async {
    final texts = AppLocalizations.of(context);
    final ok = await ConfirmDeleteDialog.show(
      context,
      message: texts.bin_eraseConfirm,
      confirmLabel: texts.bin_eraseConfirmButton,
    );
    if (!ok || !mounted) return;
    await _run(() => ref.read(binRepositoryProvider).eraseNow(entry));
  }

  Future<void> _emptyBin() async {
    final texts = AppLocalizations.of(context);
    final ok = await ConfirmDeleteDialog.show(
      context,
      message: texts.bin_emptyConfirm,
      confirmLabel: texts.bin_emptyButton,
    );
    if (!ok || !mounted) return;
    await _run(() => ref.read(binRepositoryProvider).emptyBin());
  }

  String _typeName(AppLocalizations texts, BinKind kind) => switch (kind) {
    BinKind.profile => texts.bin_typeProfile,
    BinKind.doctorVisit => texts.bin_typeDoctorVisit,
    BinKind.medicine => texts.bin_typeMedicine,
    BinKind.medicineDose => texts.bin_typeMedicineDose,
    BinKind.foodEntry => texts.bin_typeFoodEntry,
    BinKind.activity => texts.bin_typeActivity,
    BinKind.symptom => texts.bin_typeSymptom,
  };

  String _date(int utcMs) {
    final zone = ref.watch(displayZoneProvider).value;
    if (zone == null) return '';
    final p = zone.localAt(utcMs).localDate.split('-').map(int.parse).toList();
    return DateFormat('d MMM yyyy').format(DateTime(p[0], p[1], p[2]));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final entries = ref.watch(binEntriesProvider);
    final list = entries.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.bin_title),
        actions: [
          TextButton(
            onPressed: (list == null || list.isEmpty || _busy)
                ? null
                : _emptyBin,
            child: Text(
              texts.bin_emptyButton,
              style: (list == null || list.isEmpty || _busy)
                  ? null
                  : TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: entries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text(texts.error_generic)),
        data: (items) => items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(texts.bin_empty, textAlign: TextAlign.center),
                ),
              )
            : _grouped(context, texts, items),
      ),
    );
  }

  Widget _grouped(
    BuildContext context,
    AppLocalizations texts,
    List<BinEntry> items,
  ) {
    final groups = <String, List<BinEntry>>{};
    for (final item in items) {
      groups.putIfAbsent(item.profileId, () => []).add(item);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final group in groups.values) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              group.first.profileName,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ),
          for (final entry in group) _tile(context, texts, entry),
        ],
      ],
    );
  }

  Widget _tile(BuildContext context, AppLocalizations texts, BinEntry entry) {
    final type = _typeName(texts, entry.kind);
    final canRestore = entry.kind == BinKind.profile || !entry.profileDeleted;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(type, style: Theme.of(context).textTheme.labelLarge),
            Text(entry.summary ?? texts.bin_notSpecified(type)),
            const SizedBox(height: 4),
            Text(
              '${texts.bin_deletedOn(_date(entry.deletedUtcMs))} · '
              '${texts.bin_erasedIn(entry.daysLeft)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (!canRestore)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  texts.bin_restoreProfileFirst,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                if (canRestore)
                  TextButton(
                    onPressed: _busy ? null : () => _restore(entry),
                    child: Text(texts.bin_restore),
                  ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: _busy ? null : () => _erase(entry),
                  child: Text(texts.bin_eraseNow),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
