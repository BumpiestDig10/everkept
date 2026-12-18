import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/timeline/domain/timeline_length.dart';

void main() {
  test('UT-TL-22 latestAllowedStart = today - (length - 1) days', () {
    expect(latestAllowedStart('2026-11-15', 1), '2026-11-15');
    expect(latestAllowedStart('2026-11-15', 7), '2026-11-09');
    expect(latestAllowedStart('2026-11-15', 30), '2026-10-17');
    expect(latestAllowedStart('2027-01-03', 30), '2026-12-05');
  });

  test('the presets are 1, 7 and 30 days', () {
    expect(TimelineLength.values.map((l) => l.days), [1, 7, 30]);
  });

  test('clampStart moves a too-late start back and leaves others alone', () {
    expect(clampStart('2026-11-15', '2026-11-15', 7), '2026-11-09');
    expect(clampStart('2026-11-09', '2026-11-15', 7), '2026-11-09');
    expect(clampStart('2026-11-01', '2026-11-15', 7), '2026-11-01');
  });
}
