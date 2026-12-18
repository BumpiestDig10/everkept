import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/backup_cipher.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/backup/data/backup_export_service.dart';
import 'package:health_journal/features/backup/data/backup_serializer.dart';
import 'package:health_journal/features/backup/data/storage_space.dart';

import '../../core/db/test_db.dart';
import 'backup_fixtures.dart';

class _Space implements StorageSpace {
  int? free;
  final List<String> asked = [];

  @override
  Future<int?> allocatableBytes(String path) async {
    asked.add(path);
    return free;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestDb t;
  late Directory dir;
  late TempFiles temp;
  late _Space space;
  late int derived;
  late BackupExportService service;

  setUp(() async {
    t = await TestDb.create();
    await seedEveryTable(t.db);
    dir = await Directory.systemTemp.createTemp('hj_backup_');
    temp = TempFiles(Directory('${dir.path}/hj_tmp'));
    space = _Space();
    derived = 0;
    service = BackupExportService(
      serializer: BackupSerializer(t.db),
      space: space,
      temp: temp,
      clock: FakeClock(DateTime(2026, 11, 15, 9, 5)),
      appVersion: '1.0.0+1',
      params: const BackupKdfParams(m: 19456, t: 1, p: 1),
      deriveKey: ({required password, required salt, required params}) {
        derived++;
        return fastKey(password: password, salt: salt, params: params);
      },
    );
  });
  tearDown(() async {
    await t.dispose();
    dir.deleteSync(recursive: true);
  });

  List<FileSystemEntity> tempEntries() =>
      temp.root.existsSync() ? temp.root.listSync() : [];

  test('UT-BAK-17 too little space gives E-BAK-604 before anything is '
      'written', () async {
    final overview = await service.overview();
    for (final include in [false, true]) {
      final needed = overview.estimate(includeAttachments: include);
      // One byte less than 1.1 times the estimate.
      space.free = (needed * 110 + 99) ~/ 100 - 1;
      await expectLater(
        service.create(password: backupPassword, includeAttachments: include),
        throwsA(
          isA<Exception>().having(
            (e) => '$e',
            'text',
            'BackupError(E-BAK-604)',
          ),
        ),
      );
      expect(tempEntries(), isEmpty);
      expect(derived, 0);
    }
    expect(space.asked.toSet(), {temp.root.path});
    // Exactly enough goes on.
    final needed = overview.estimate(includeAttachments: true);
    space.free = (needed * 110 + 99) ~/ 100;
    final file = await service.create(
      password: backupPassword,
      includeAttachments: true,
    );
    expect(File(file.path).existsSync(), isTrue);
    await service.delete(file);
    expect(tempEntries(), isEmpty);
  });

  test('UT-BAK-17 an unknown amount of space lets the export go on', () async {
    space.free = null;
    final file = await service.create(
      password: backupPassword,
      includeAttachments: true,
    );
    expect(file.fileName, 'Everkept_backup_2026-11-15_0905.everkept');
    expect(File(file.path).parent.path, temp.root.path);
    final bytes = File(file.path).readAsBytesSync();
    expect(String.fromCharCodes(bytes.take(8)), 'EVERKEPT');
    // Nothing readable reaches the disk.
    expect(String.fromCharCodes(bytes), isNot(contains('City Hospital')));
    final backup = await parseFile(bytes);
    expect(backup.attachmentsWithData, {'att1', 'att2'});

    // The channel answers "unknown" when Android fails.
    const channel = MethodChannel('com.healthjournal.app/storage');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return 5000;
    });
    const real = ChannelStorageSpace();
    expect(await real.allocatableBytes('/x'), 5000);
    expect(calls.single.method, 'allocatableBytes');
    expect(calls.single.arguments, {'path': '/x'});
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => throw PlatformException(code: 'unknown'),
    );
    expect(await real.allocatableBytes('/x'), isNull);
    messenger.setMockMethodCallHandler(channel, null);
    expect(await real.allocatableBytes('/x'), isNull);
  });

  test('WT-BAK-02 the estimate is data.json, plus the attachment bytes when '
      'included', () async {
    // A row without data is counted but adds no bytes.
    await addAttachment(t.db, 'att9', 'food_entry', 'f1', size: 999);
    final overview = await service.overview();
    expect(overview.profiles, 1);
    expect(overview.records, 6);
    expect(overview.attachments, 3);
    expect(overview.attachmentBytes, 150003);
    final plain = await plaintextOf(t.db, includeAttachments: false);
    final json = entriesOf(plain).first.data.length;
    // The export's time has as many digits here, so only it may differ.
    expect(overview.jsonBytes, closeTo(json, 16));
    expect(overview.estimate(includeAttachments: false), overview.jsonBytes);
    expect(
      overview.estimate(includeAttachments: true),
      overview.jsonBytes + 150003,
    );
  });
}
