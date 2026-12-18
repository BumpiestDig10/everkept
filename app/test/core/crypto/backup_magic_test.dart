import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'aead_stream_test.dart' show failsWith, open, pattern, seal;

void main() {
  // UT-BAK-23 (owner Q-104): the magic is EVERKEPT; a file with the old magic
  // HJBACKUP, otherwise valid, is refused with E-BAK-601 and nothing is read.
  // The export name `Everkept_backup_<…>.everkept` is checked in
  // test/features/backup/backup_export_test.dart.
  test('UT-BAK-23 a new file starts with EVERKEPT and the old HJBACKUP magic '
      'is refused with E-BAK-601', () async {
    final file = await seal(pattern(100));
    expect(latin1.decode(file.sublist(0, 8)), 'EVERKEPT');
    expect(await open(file), [pattern(100)]);

    final old = file.sublist(0)..setRange(0, 8, latin1.encode('HJBACKUP'));
    await expectLater(open(old), failsWith('E-BAK-601'));
  });
}
