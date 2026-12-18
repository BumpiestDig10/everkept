import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqlite3/common.dart';

class _MockDb extends Mock implements CommonDatabase {}

void main() {
  test('a SQLite build without a cipher stops before any key is set', () {
    final raw = _MockDb();
    when(() => raw.select('PRAGMA cipher;'))
        .thenReturn(ResultSet(const [], const [], const []));
    expect(
      () => applySetup(raw, 'ab' * 32),
      throwsA(
        isA<StateError>().having((e) => e.message, 'message', contains('101')),
      ),
    );
    verifyNever(() => raw.execute(any()));
  });
}
