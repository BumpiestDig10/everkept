import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/core/ui/event_time_field.dart';
import 'package:health_journal/core/ui/event_time_label.dart';
import 'package:health_journal/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class _FixedZone extends DisplayZoneController {
  _FixedZone(this.zone);

  final ZoneRef zone;

  @override
  Future<ZoneRef> build() async => zone;
}

// 10:00 AM on 17 Nov 2026 in Asia/Kolkata.
final DateTime _now = DateTime.utc(2026, 11, 17, 4, 30);
const String _today = '2026-11-17';

ZoneRef get _kolkata => ZoneRef.iana('Asia/Kolkata');
ZoneRef get _newYork => ZoneRef.iana('America/New_York');

EventTime _approx(String date, int minute, [ZoneRef? zone]) =>
    EventTime.approx(localDate: date, minute: minute, zone: zone ?? _kolkata);

Widget _app({required Widget child, ZoneRef? display, bool use24 = false}) =>
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        displayZoneProvider.overrideWith(() => _FixedZone(display ?? _kolkata)),
        use24HourProvider.overrideWith((ref) => Stream.value(use24)),
        clockProvider.overrideWithValue(FakeClock(_now)),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

/// Pumps one field whose value the test can read in [current].
class _Harness {
  _Harness(
    this.tester, {
    this.initial,
    this.allowNow = false,
    this.allowFuture = false,
    this.notBefore,
    this.display,
    this.use24 = false,
  });

  final WidgetTester tester;
  final EventTime? initial;
  final bool allowNow;
  final bool allowFuture;
  final EventTime? notBefore;
  final ZoneRef? display;
  final bool use24;
  late EventTime? current = initial;

  Future<void> pump() async {
    await tester.pumpWidget(
      _app(
        display: display,
        use24: use24,
        child: StatefulBuilder(
          builder: (context, setState) => EventTimeField(
            label: 'Start',
            value: current,
            allowStartingNow: allowNow,
            allowFutureDates: allowFuture,
            notBefore: notBefore,
            onChanged: (value) => setState(() => current = value),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> _settle(WidgetTester tester) => tester.pumpAndSettle();

/// Types [hour] and [minute] into Material's time picker (its text entry
/// mode) and presses OK. In 12-hour style the AM/PM part stays as it was.
Future<void> _enterTime(WidgetTester tester, int hour, int minute) async {
  await tester.tap(find.byIcon(Icons.keyboard_outlined));
  await tester.pumpAndSettle();
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), '$hour');
  await tester.enterText(fields.at(1), minute.toString().padLeft(2, '0'));
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('WT-TIME-01 the mode selector; Starting now only when allowed', (
    tester,
  ) async {
    final plain = _Harness(tester);
    await plain.pump();
    for (final mode in [
      'Not set',
      'Approximate time',
      'Time of day',
      'Date only',
    ]) {
      expect(find.text(mode), findsOneWidget, reason: mode);
    }
    expect(find.text('Starting now'), findsNothing);

    final withNow = _Harness(tester, allowNow: true);
    await withNow.pump();
    expect(find.text('Starting now'), findsOneWidget);
    await tester.tap(find.text('Starting now'));
    await _settle(tester);
    expect(withNow.current!.kind, EventTimeKind.live);
    expect(withNow.current!.minute, 600);
    expect(withNow.current!.tzId, 'Asia/Kolkata');
    expect(find.text('~10:00 AM IST'), findsOneWidget); // "~" like every time
  });

  testWidgets('WT-TIME-02 the approximate picker allows any minute (8:13)', (
    tester,
  ) async {
    final h = _Harness(tester);
    await h.pump();
    await tester.tap(find.text('Approximate time'));
    await _settle(tester);
    expect(h.current!.localDate, _today);
    expect(h.current!.minute, 600); // the current minute, not rounded

    await tester.tap(find.text('Time'));
    await _settle(tester);
    await _enterTime(tester, 8, 13);
    expect(h.current!.minute, 493);
    expect(h.current!.kind, EventTimeKind.approx);
    expect(find.text('8:13 AM IST'), findsOneWidget);
  });

  testWidgets('WT-TIME-02 the picker shows 12 or 24 hours by the app setting', (
    tester,
  ) async {
    final twelve = _Harness(tester, initial: _approx(_today, 13 * 60 + 5));
    await twelve.pump();
    await tester.tap(find.text('Time'));
    await _settle(tester);
    expect(find.text('PM'), findsWidgets);
    await tester.tap(find.text('Cancel'));
    await _settle(tester);

    final twentyFour = _Harness(
      tester,
      initial: _approx(_today, 13 * 60 + 5),
      use24: true,
    );
    await twentyFour.pump();
    await tester.tap(find.text('Time'));
    await _settle(tester);
    expect(find.text('PM'), findsNothing);
    expect(find.text('AM'), findsNothing);
  });

  testWidgets('WT-TIME-02 24-hour style follows the setting', (tester) async {
    final h = _Harness(tester, initial: _approx(_today, 493), use24: true);
    await h.pump();
    expect(find.text('08:13 IST'), findsOneWidget);
  });

  testWidgets('WT-TIME-03 the bucket chips show their ranges', (tester) async {
    final h = _Harness(tester);
    await h.pump();
    await tester.tap(find.text('Time of day'));
    await _settle(tester);
    expect(h.current!.kind, EventTimeKind.bucket);
    for (final chip in [
      'Late night (12:00 AM–3:59 AM)',
      'Early morning (4:00 AM–7:59 AM)',
      'Morning (8:00 AM–11:59 AM)',
      'Afternoon (12:00 PM–3:59 PM)',
      'Evening (4:00 PM–7:59 PM)',
      'Night (8:00 PM–11:59 PM)',
    ]) {
      expect(find.text(chip), findsOneWidget, reason: chip);
    }
    await tester.tap(find.text('Evening (4:00 PM–7:59 PM)'));
    await _settle(tester);
    expect(h.current!.bucket, TimeBucket.evening);
  });

  testWidgets('WT-TIME-04 a future date is blocked', (tester) async {
    final h = _Harness(tester, initial: _approx(_today, 600));
    await h.pump();
    await tester.tap(find.text('Date'));
    await _settle(tester);
    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(picker.lastDate, DateTime(2026, 11, 17));
    await tester.tap(find.text('18'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await _settle(tester);
    expect(h.current!.localDate, _today);
  });

  testWidgets('WT-TIME-04 medicine course dates may be in the future', (
    tester,
  ) async {
    final h = _Harness(
      tester,
      initial: EventTime.dateOnly(localDate: _today, zone: _kolkata),
      allowFuture: true,
    );
    await h.pump();
    await tester.tap(find.text('Date'));
    await _settle(tester);
    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(picker.lastDate.isAfter(DateTime(2026, 11, 17)), isTrue);
    await tester.tap(find.text('18'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await _settle(tester);
    expect(h.current!.localDate, '2026-11-18');
    expect(find.text("Date can't be in the future."), findsNothing);
  });

  testWidgets('WT-TIME-04 a date after today that is already stored shows '
      'the error', (tester) async {
    final h = _Harness(tester, initial: _approx('2026-11-20', 600));
    await h.pump();
    expect(find.text("Date can't be in the future."), findsOneWidget);
  });

  group('WT-TIME-05 the end picker', () {
    testWidgets('refuses a time at or before the start and opens again', (
      tester,
    ) async {
      final start = _approx(_today, 600); // 10:00 AM
      final h = _Harness(
        tester,
        notBefore: start,
        initial: _approx(_today, 660), // 11:00 AM, a valid end
      );
      await h.pump();
      const help = 'The end must be after the start.';
      expect(find.text(help), findsNothing);

      // Before the start: refused, the picker opens again at the start with
      // the help text, and the old value stays.
      await tester.tap(find.text('Time'));
      await _settle(tester);
      expect(find.text(help), findsNothing);
      await _enterTime(tester, 9, 30);
      expect(find.text(help), findsOneWidget);
      expect(h.current!.minute, 660);
      // The picker is open again at the start time (10:00).
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final shown = tester
          .widgetList<TextField>(find.byType(TextField))
          .map((f) => f.controller?.text)
          .toList();
      expect(shown, ['10', '00']);

      // The start time itself is refused too.
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text(help), findsOneWidget);
      expect(h.current!.minute, 660);

      // Cancel keeps the old value.
      await tester.tap(find.text('Cancel'));
      await _settle(tester);
      expect(find.text(help), findsNothing);
      expect(h.current!.minute, 660);

      // One minute after the start is accepted.
      await tester.tap(find.text('Time'));
      await _settle(tester);
      await _enterTime(tester, 10, 1);
      expect(h.current!.minute, 601);
      expect(find.text(help), findsNothing);
    });

    testWidgets('disables buckets that end before the start', (tester) async {
      final start = _approx(_today, 14 * 60); // 2:00 PM
      final h = _Harness(tester, notBefore: start);
      await h.pump();
      await tester.tap(find.text('Time of day'));
      await _settle(tester);
      ChoiceChip chip(String prefix) => tester.widget<ChoiceChip>(
        find.byWidgetPredicate(
          (w) =>
              w is ChoiceChip &&
              w.label is Text &&
              (w.label as Text).data!.startsWith(prefix),
        ),
      );
      expect(chip('Morning').onSelected, isNull);
      expect(chip('Afternoon').onSelected, isNotNull); // still 2 PM to 3:59
      expect(chip('Evening').onSelected, isNotNull);
    });

    testWidgets('the date picker offers no day before the start', (
      tester,
    ) async {
      final start = _approx('2026-11-15', 600);
      final h = _Harness(
        tester,
        notBefore: start,
        initial: _approx(_today, 700),
      );
      await h.pump();
      await tester.tap(find.text('Date'));
      await _settle(tester);
      await tester.tap(find.text('14')); // before the start day: disabled
      await tester.pump();
      await tester.tap(find.text('OK'));
      await _settle(tester);
      expect(h.current!.localDate, _today);
    });
  });

  group('WT-TIME-06 a time from another zone', () {
    testWidgets('is edited in its own zone and shows the converted hint', (
      tester,
    ) async {
      // 8:00 AM IST on 15 Nov 2026, while the phone is in New York.
      final h = _Harness(
        tester,
        initial: _approx('2026-11-15', 480),
        display: _newYork,
      );
      await h.pump();
      expect(
        find.text(
          'Recorded in IST (Asia/Kolkata). Shown here as ~9:30 PM EST.',
        ),
        findsOneWidget,
      );
      // The picker row shows the time in the recorded zone.
      expect(find.text('8:00 AM IST'), findsOneWidget);

      await tester.tap(find.text('Time'));
      await _settle(tester);
      await _enterTime(tester, 9, 5);
      final edited = h.current!;
      expect(edited.tzId, 'Asia/Kolkata');
      expect(edited.utcOffsetMin, 330);
      expect(edited.minute, 545);
      expect(
        find.text(
          'Recorded in IST (Asia/Kolkata). Shown here as ~10:35 PM EST.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a time in the phone zone shows no hint', (tester) async {
      final h = _Harness(tester, initial: _approx('2026-11-15', 480));
      await h.pump();
      expect(find.textContaining('Recorded in'), findsNothing);
    });
  });

  group('WT-TIME-07 not set by default', () {
    testWidgets('every time field starts as Not set', (tester) async {
      final h = _Harness(tester);
      await h.pump();
      final notSet = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Not set'),
      );
      expect(notSet.selected, isTrue);
      expect(h.current, isNull);
      expect(find.text('Date'), findsNothing);
      expect(find.text('Time'), findsNothing);
    });

    testWidgets('Date only shows a date picker only', (tester) async {
      final h = _Harness(tester);
      await h.pump();
      await tester.tap(find.text('Date only'));
      await _settle(tester);
      expect(h.current!.kind, EventTimeKind.dateOnly);
      expect(h.current!.localDate, _today);
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Time'), findsNothing);
      expect(find.textContaining('Morning ('), findsNothing);
      // The date-only time is never converted: no zone hint.
      expect(find.textContaining('Recorded in'), findsNothing);
    });

    testWidgets('choosing Not set again clears the time', (tester) async {
      final h = _Harness(tester, initial: _approx(_today, 600));
      await h.pump();
      await tester.tap(find.text('Not set'));
      await _settle(tester);
      expect(h.current, isNull);
    });
  });

  group('EventTimeLabel', () {
    Future<void> pumpLabel(
      WidgetTester tester,
      Widget label, {
      ZoneRef? display,
      bool use24 = false,
    }) async {
      await tester.pumpWidget(
        _app(child: label, display: display, use24: use24),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('always shows "~", also for a live time', (tester) async {
      await pumpLabel(tester, EventTimeLabel(_approx(_today, 493)));
      expect(find.text('~8:13 AM IST'), findsOneWidget);
      await pumpLabel(
        tester,
        EventTimeLabel(
          EventTime.live(localDate: _today, minute: 600, zone: _kolkata),
        ),
      );
      expect(find.text('~10:00 AM IST'), findsOneWidget);
    });

    testWidgets('converts to the phone zone and follows 24-hour', (
      tester,
    ) async {
      await pumpLabel(
        tester,
        EventTimeLabel(_approx('2026-11-15', 480)),
        display: _newYork,
        use24: true,
      );
      expect(find.text('~21:30 EST'), findsOneWidget);
    });

    testWidgets('bucket, converted bucket, date only and "Recorded at"', (
      tester,
    ) async {
      final morning = EventTime.bucket(
        localDate: '2026-11-15',
        bucket: TimeBucket.morning,
        zone: _kolkata,
      );
      await pumpLabel(tester, EventTimeLabel(morning));
      expect(find.text('sometime in the morning'), findsOneWidget);
      await pumpLabel(tester, EventTimeLabel(morning), display: _newYork);
      expect(
        find.text('sometime between ~9:30 PM and ~1:29 AM EST'),
        findsOneWidget,
      );
      await pumpLabel(
        tester,
        EventTimeLabel(
          EventTime.dateOnly(localDate: '2026-11-15', zone: _kolkata),
        ),
      );
      expect(find.text('time not known'), findsOneWidget);
      // 3:42 PM IST on 17 Nov 2026 = 10:12 UTC.
      await pumpLabel(
        tester,
        EventTimeLabel.entered(
          DateTime.utc(2026, 11, 17, 10, 12).millisecondsSinceEpoch,
        ),
      );
      expect(find.text('Recorded at 3:42 PM IST'), findsOneWidget);
    });
  });
}
