import '../../../core/db/app_database.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/zone_ref.dart';
import 'reminder_models.dart';

/// Most alarms the app schedules at once (D-42): Android's hard limit is 500
/// per app.
const int maxAlarmBudget = 450;

/// How far ahead water reminders are scheduled (D-42).
const int normalWaterWindowHours = 36;

/// The shortest water window the budget may shrink it to (D-42).
const int minWaterWindowHours = 12;

/// A reminder together with what its notification needs.
final class PlanItem {
  /// Creates an item. [minute] is the minute of the day of a fixed-time
  /// reminder (for a medicine, that of its schedule time); [medicine] and
  /// [detail] feed the text shown with "Show details".
  const PlanItem({required this.row, this.minute, this.medicine, this.detail});

  /// The stored reminder.
  final ReminderRow row;

  /// The effective minute of the day (not used by water).
  final int? minute;

  /// A medicine reminder's medicine name.
  final String? medicine;

  /// A medicine reminder's second line (strength and amount).
  final String? detail;
}

/// One operating-system notification to schedule.
final class PlannedAlarm {
  /// Creates an alarm.
  const PlannedAlarm({
    required this.item,
    required this.fireMinute,
    required this.weekday,
    required this.repeat,
    required this.localDate,
    this.lastOfWindow = false,
  });

  /// The reminder it belongs to.
  final PlanItem item;

  /// The minute of the day it fires.
  final int fireMinute;

  /// 0 = Monday … 6 = Sunday, or `null` for every day.
  final int? weekday;

  /// How it repeats; water slots are single.
  final NotificationRepeat repeat;

  /// The date of the first (or only) firing.
  final String localDate;

  /// True for the last water slot of the window (D-42).
  final bool lastOfWindow;
}

/// The alarms to schedule and how they were fitted into the budget.
final class ReminderPlan {
  /// Creates a plan.
  const ReminderPlan({
    required this.alarms,
    required this.waterWindowHours,
    required this.overBudget,
  });

  /// Every alarm, in the order of the items.
  final List<PlannedAlarm> alarms;

  /// The water window that was used, 12–36 hours.
  final int waterWindowHours;

  /// True when even the shortest window leaves more than [maxAlarmBudget].
  final bool overBudget;

  /// The number of alarms.
  int get count => alarms.length;
}

/// Works out the notifications of [items] from [nowUtcMs] in [zone]
/// (`09_PHASES.md` P9-T3). Pure: no clock, no database, no plugin.
///
/// Medicine, food, sleep and exercise reminders become repeating alarms: one
/// daily alarm when every weekday is on, otherwise one weekly alarm per chosen
/// weekday (UT-REM-01, UT-REM-04). Water reminders become single alarms for
/// every slot in the next [normalWaterWindowHours] hours (UT-REM-03, 10); the
/// window shrinks, to 12 hours at least, when the total would pass the budget
/// (UT-REM-13).
ReminderPlan planReminders({
  required List<PlanItem> items,
  required int nowUtcMs,
  required ZoneRef zone,
}) {
  final now = zone.localAt(nowUtcMs);
  final fixed = <PlannedAlarm>[];
  for (final item in items) {
    final type = ReminderType.fromKey(item.row.reminderType);
    if (type == null || type == ReminderType.water) continue;
    final minute = item.minute;
    if (minute == null) continue;
    fixed.addAll(_fixedAlarms(item, minute, now));
  }
  ReminderPlan? last;
  for (var hours = normalWaterWindowHours; ; hours--) {
    final alarms = <PlannedAlarm>[...fixed];
    for (final item in items) {
      if (item.row.reminderType == ReminderType.water.key) {
        alarms.addAll(_waterAlarms(item, nowUtcMs, now.localDate, zone, hours));
      }
    }
    final over = alarms.length > maxAlarmBudget;
    last = ReminderPlan(
      alarms: alarms,
      waterWindowHours: hours,
      overBudget: over,
    );
    if (!over || hours <= minWaterWindowHours) return last;
  }
}

List<PlannedAlarm> _fixedAlarms(PlanItem item, int minute, LocalMoment now) {
  final mask = item.row.weekdaysMask;
  if (mask == Weekdays.every) {
    return [
      PlannedAlarm(
        item: item,
        fireMinute: minute,
        weekday: null,
        repeat: NotificationRepeat.daily,
        localDate: minute > now.minute
            ? now.localDate
            : LocalDate.addDays(now.localDate, 1),
      ),
    ];
  }
  final alarms = <PlannedAlarm>[];
  for (var day = 0; day < 7; day++) {
    if (mask & (1 << day) == 0) continue;
    for (var ahead = 0; ahead <= 7; ahead++) {
      final date = LocalDate.addDays(now.localDate, ahead);
      if (_weekdayOf(date) != day) continue;
      if (ahead == 0 && minute <= now.minute) continue;
      alarms.add(
        PlannedAlarm(
          item: item,
          fireMinute: minute,
          weekday: day,
          repeat: NotificationRepeat.weekly,
          localDate: date,
        ),
      );
      break;
    }
  }
  return alarms;
}

List<PlannedAlarm> _waterAlarms(
  PlanItem item,
  int nowUtcMs,
  String today,
  ZoneRef zone,
  int windowHours,
) {
  final row = item.row;
  final start = row.windowStartMinute;
  final end = row.windowEndMinute;
  final interval = row.intervalMinutes;
  if (start == null || end == null || interval == null || interval <= 0) {
    return const [];
  }
  final until = nowUtcMs + windowHours * Duration.millisecondsPerHour;
  final slots = <({String date, int minute, int utcMs, int weekday})>[];
  // 36 hours reach at most the third calendar day.
  for (var ahead = 0; ahead <= 2; ahead++) {
    final date = LocalDate.addDays(today, ahead);
    final weekday = _weekdayOf(date);
    if (row.weekdaysMask & (1 << weekday) == 0) continue;
    for (var minute = start; minute <= end; minute += interval) {
      final utc = zone.resolveLocal(date, minute).utcMs;
      if (utc > nowUtcMs && utc <= until) {
        slots.add((date: date, minute: minute, utcMs: utc, weekday: weekday));
      }
    }
  }
  slots.sort((a, b) => a.utcMs.compareTo(b.utcMs));
  return [
    for (var i = 0; i < slots.length; i++)
      PlannedAlarm(
        item: item,
        fireMinute: slots[i].minute,
        weekday: slots[i].weekday,
        repeat: NotificationRepeat.none,
        localDate: slots[i].date,
        lastOfWindow: i == slots.length - 1,
      ),
  ];
}

/// 0 = Monday … 6 = Sunday.
int _weekdayOf(String date) {
  final parts = date.split('-');
  return DateTime.utc(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      ).weekday -
      1;
}
