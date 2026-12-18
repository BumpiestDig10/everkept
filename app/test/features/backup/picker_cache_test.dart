import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/backup/data/picker_cache.dart';

void main() {
  test('UT-BAK-21 the start-up step clears the picker cache once', () async {
    var cleared = 0;
    final logged = <String>[];
    await clearPickerCache(
      clear: () async => cleared++,
      log: (area, code, [error]) => logged.add(code),
    );
    expect(cleared, 1);
    expect(logged, isEmpty);
  });

  test('UT-BAK-21 a clearer that throws is logged and the start goes on', () {
    final logged = <(String, String, Object?)>[];
    return expectLater(
      clearPickerCache(
        clear: () async => throw StateError('no cache'),
        log: (area, code, [error]) => logged.add((area, code, error)),
      ),
      completes,
    ).then((_) {
      expect(logged.single.$1, 'backup');
      expect(logged.single.$2, 'E-GEN-901');
      expect(logged.single.$3, isStateError);
    });
  });

  // main() needs the real plugins, so its one call is checked in the source.
  test('UT-BAK-21 main calls the step once, before the first screen', () {
    final main = File('lib/main.dart').readAsStringSync();
    const call = 'await clearPickerCache();';
    expect(call.allMatches(main), hasLength(1));
    expect(main.indexOf(call), lessThan(main.indexOf('runApp(')));
  });
}
