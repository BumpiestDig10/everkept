import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/files/temp_files.dart';

void main() {
  late Directory base;
  late TempFiles temp;

  setUp(() async {
    base = await Directory.systemTemp.createTemp('hj_files_test_');
    temp = TempFiles(Directory('${base.path}/hj_tmp'));
  });
  tearDown(() => base.deleteSync(recursive: true));

  test('UT-FILE-01 sweep empties hj_tmp and nothing outside it', () async {
    final outside = File('${base.path}/keep.txt')..writeAsStringSync('keep');
    final nearby = Directory('${base.path}/hj_tmp_other')..createSync();
    File('${nearby.path}/a.txt').writeAsStringSync('a');

    final a = temp.newFile('jpg')..writeAsStringSync('a');
    final b = temp.newFile('pdf')..writeAsStringSync('b');
    final sub = Directory('${temp.root.path}/sub')..createSync();
    File('${sub.path}/c.bin').writeAsStringSync('c');
    expect(temp.root.listSync().length, 3);

    await temp.sweep();

    expect(temp.root.existsSync(), isTrue);
    expect(temp.root.listSync(), isEmpty);
    expect(a.existsSync(), isFalse);
    expect(b.existsSync(), isFalse);
    expect(outside.existsSync(), isTrue);
    expect(File('${nearby.path}/a.txt').existsSync(), isTrue);
  });

  test(
    'newFile gives random names inside the folder, with a clean extension',
    () {
      final a = temp.newFile('jpg');
      final b = temp.newFile('.p/d f');
      final c = temp.newFile('');
      expect(a.parent.path, temp.root.path);
      expect(a.path, endsWith('.jpg'));
      expect(b.path, endsWith('.pdf'));
      expect(c.path.contains('.'), isFalse);
      expect({a.path, b.path, c.path}.length, 3);
      expect(a.existsSync(), isFalse);
    },
  );

  test('sweep creates the folder when missing; delete is safe twice', () async {
    expect(temp.root.existsSync(), isFalse);
    await temp.sweep();
    expect(temp.root.existsSync(), isTrue);
    final f = temp.newFile('txt')..writeAsStringSync('x');
    await temp.delete(f);
    await temp.delete(f);
    expect(f.existsSync(), isFalse);
  });
}
