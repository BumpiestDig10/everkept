import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/event_time.dart';
import 'package:health_journal/core/time/time_input_rules.dart';
import 'package:health_journal/core/time/zone_ref.dart';

void main() {
  const today = '2026-11-17';
  final zone = ZoneRef.iana('Asia/Kolkata');

  test('UT-VAL-11 event dates after today are rejected', () {
    expect(TimeInputRules.isDateAllowed('2026-11-18', today), isFalse);
    expect(TimeInputRules.isDateAllowed('2027-01-01', today), isFalse);
  });

  test('UT-VAL-11 today and past dates are accepted', () {
    expect(TimeInputRules.isDateAllowed(today, today), isTrue);
    expect(TimeInputRules.isDateAllowed('2020-02-29', today), isTrue);
  });

  test('UT-VAL-11 medicine course dates may be in the future', () {
    expect(
      TimeInputRules.isDateAllowed('2026-12-31', today, allowFuture: true),
      isTrue,
    );
  });

  test('UT-VAL-11 a later time today is allowed, a later date is not', () {
    final laterToday = EventTime.approx(
      localDate: today,
      minute: 1439,
      zone: zone,
    );
    final tomorrow = EventTime.approx(
      localDate: '2026-11-18',
      minute: 0,
      zone: zone,
    );
    expect(TimeInputRules.isTimeAllowed(laterToday, today), isTrue);
    expect(TimeInputRules.isTimeAllowed(tomorrow, today), isFalse);
    expect(TimeInputRules.isTimeAllowed(null, today), isTrue);
  });
}
