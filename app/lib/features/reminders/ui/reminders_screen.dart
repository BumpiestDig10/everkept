import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/notifications/notification_providers.dart';
import '../../../core/time/time_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/reminder_models.dart';
import '../providers.dart';
import 'reminder_permission.dart';
import 'reminder_refusal_text.dart';
import 'reminder_texts.dart';

/// The `/more/reminders` screen: the reminders of the active profile with an
/// on/off switch each, a "+" to add one, and the "Precise reminders" switch
/// (F-24..F-26, `03_UI_SCREENS.md`).
class RemindersScreen extends ConsumerWidget {
  /// Creates the screen.
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final items = ref.watch(remindersProvider).value ?? const [];
    final use24Hour = ref.watch(use24HourProvider).value ?? false;
    // Not before the app has asked on Android 13 or newer (owner Q-95).
    final blocked = ref.watch(notificationsBlockedProvider).value ?? false;
    final precise = ref.watch(preciseRemindersProvider).value ?? false;
    final masterOn = ref.watch(notificationsEnabledProvider).value ?? true;
    return Scaffold(
      appBar: AppBar(title: Text(texts.more_reminders)),
      floatingActionButton: FloatingActionButton(
        tooltip: texts.reminders_add,
        onPressed: () => _chooseType(context),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        children: [
          // Android's block turns the switch off too: one banner only (Q-93).
          if (!masterOn && !blocked)
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(texts.reminders_masterOff),
              ),
            ),
          if (blocked)
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(texts.reminders_notificationsOff),
              ),
            ),
          SwitchListTile(
            title: Text(texts.reminders_preciseTitle),
            subtitle: Text(texts.reminders_preciseHint),
            value: precise,
            onChanged: (on) => _setPrecise(context, ref, on),
          ),
          const Divider(),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(texts.reminders_empty),
            ),
          for (final item in items)
            ListTile(
              key: ValueKey(item.row.id),
              title: Text(reminderTitle(texts, item)),
              subtitle: Text(
                [
                  reminderSubtitle(texts, item, use24Hour: use24Hour),
                  if (item.isScheduleReminder) texts.reminders_medicineHint,
                ].join('\n'),
              ),
              isThreeLine: item.isScheduleReminder,
              onTap: item.isScheduleReminder
                  ? null
                  : () => context.push('/more/reminders/${item.row.id}/edit'),
              trailing: Switch(
                value: item.row.enabled,
                onChanged: (on) => _setEnabled(context, ref, item, on),
              ),
            ),
          // Phones that stop apps in the background delay reminders (EC-NOT-03).
          // No permission is asked for this, it is only a hint.
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.battery_alert_outlined),
                  const SizedBox(width: 12),
                  Expanded(child: Text(texts.reminders_batteryHelp)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 72),
        ],
      ),
    );
  }

  Future<void> _chooseType(BuildContext context) async {
    final texts = AppLocalizations.of(context);
    final type = await showModalBottomSheet<ReminderType>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final type in const [
              ReminderType.medicine,
              ReminderType.water,
              ReminderType.food,
              ReminderType.sleep,
              ReminderType.exercise,
            ])
              ListTile(
                title: Text(reminderTypeName(texts, type)),
                onTap: () => Navigator.of(context).pop(type),
              ),
          ],
        ),
      ),
    );
    if (type != null && context.mounted) {
      unawaited(context.push('/more/reminders/new?type=${type.key}'));
    }
  }

  Future<void> _setEnabled(
    BuildContext context,
    WidgetRef ref,
    ReminderListItem item,
    bool on,
  ) async {
    final texts = AppLocalizations.of(context);
    try {
      if (on && !await askReminderPermission(context, ref)) {
        ref.invalidate(notificationsAllowedProvider);
        if (context.mounted) _show(context, texts.reminders_savedOff);
        return;
      }
      await ref.read(remindersRepositoryProvider).setEnabled(item.row.id, on);
      ref.invalidate(notificationsAllowedProvider);
    } on ReminderRefused catch (refused) {
      if (context.mounted) {
        _show(context, reminderRefusalText(texts, refused));
      }
    } on Object catch (error) {
      Log.e('reminders', 'E-GEN-901', error);
      if (context.mounted) _show(context, texts.error_generic);
    }
  }

  Future<void> _setPrecise(BuildContext context, WidgetRef ref, bool on) async {
    final texts = AppLocalizations.of(context);
    final gateway = ref.read(notificationGatewayProvider);
    try {
      if (on && !await gateway.canScheduleExact()) {
        if (!context.mounted) return;
        final go = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(texts.reminders_preciseExplainTitle),
            content: Text(texts.reminders_preciseExplainBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(texts.notif_permNotNow),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(texts.notif_permAllow),
              ),
            ],
          ),
        );
        if (go != true) return;
        if (!await gateway.requestExactAlarms()) {
          ref.invalidate(preciseRemindersProvider);
          if (context.mounted) _show(context, texts.reminders_preciseDenied);
          return;
        }
      }
      await ref.read(reminderSchedulerProvider).setPrecise(on);
      ref.invalidate(preciseRemindersProvider);
    } on Object catch (error) {
      Log.e('reminders', 'E-GEN-901', error);
      if (context.mounted) _show(context, texts.error_generic);
    }
  }

  void _show(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
