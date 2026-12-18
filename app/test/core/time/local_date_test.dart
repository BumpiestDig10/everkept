import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/local_date.dart';

void main() {
  test('isValid accepts real dates only', () {
    expect(LocalDate.isValid('2026-11-15'), isTrue);
    expect(LocalDate.isValid('2028-02-29'), isTrue);
    expect(LocalDate.isValid('2027-02-29'), isFalse);
    expect(LocalDate.isValid('2026-13-01'), isFalse);
    expect(LocalDate.isValid('2026-00-10'), isFalse);
    expect(LocalDate.isValid('2026-1-5'), isFalse);
    expect(LocalDate.isValid('15-11-2026'), isFalse);
    expect(LocalDate.isValid(''), isFalse);
    expect(() => LocalDate.utcMidnightMs('nope'), throwsArgumentError);
  });

  test('EC-TIME-11 a 30-day window from 31 Jan ends 1 Mar or 29 Feb', () {
    // The last day of a window is start + (length - 1) days.
    expect(LocalDate.addDays('2027-01-31', 29), '2027-03-01');
    expect(LocalDate.addDays('2028-01-31', 29), '2028-02-29');
  });

  test('addDays crosses month and year ends in both directions', () {
    expect(LocalDate.addDays('2026-12-31', 1), '2027-01-01');
    expect(LocalDate.addDays('2027-01-03', -29), '2026-12-05');
    expect(LocalDate.addDays('2026-11-15', 0), '2026-11-15');
    expect(LocalDate.addDays('2026-03-08', 1), '2026-03-09');
  });

  test('daysBetween and compare work across DST dates', () {
    expect(LocalDate.daysBetween('2026-03-01', '2026-04-01'), 31);
    expect(LocalDate.daysBetween('2026-11-15', '2026-11-01'), -14);
    expect(LocalDate.compare('2026-11-15', '2026-11-16'), lessThan(0));
    expect(LocalDate.compare('2026-11-15', '2026-11-15'), 0);
  });
}
