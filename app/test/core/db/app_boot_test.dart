import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/pin_kdf.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/errors/app_error.dart';
import 'package:health_journal/core/files/temp_files.dart';

import '../crypto/master_key_vault_test.dart' show FakeStore;

void main() {
  late Directory dir;
  late FakeStore vaultStore;
  late FakeStore bioStore;
  late MasterKeyVault vault;
  late TempFiles temp;
  late File dbFile;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('hj_boot_test_');
    vaultStore = FakeStore();
    bioStore = FakeStore();
    vault = MasterKeyVault(
      vault: vaultStore,
      bio: bioStore,
      pinParams: const PinKdfParams(m: 64, t: 1, p: 1),
    );
    temp = TempFiles(Directory('${dir.path}/tmp'));
    dbFile = File('${dir.path}/db/journal.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<BootResult> boot() =>
      bootApp(vault: vault, temp: temp, databaseFile: () async => dbFile);

  test('first launch creates the key and an encrypted database', () async {
    expect((await vault.state()).state, VaultState.uninitialised);
    final result = await boot();
    expect(result, isA<BootReady>());
    final db = (result as BootReady).database;
    await db.settingsDao.set('k', 'v');
    await db.close();
    expect((await vault.state()).state, VaultState.unlockedNoLock);
    expect(dbFile.existsSync(), isTrue);
    final header = dbFile.readAsBytesSync().sublist(0, 16);
    expect(String.fromCharCodes(header), isNot(startsWith('SQLite format 3')));
  });

  test('a second start opens the same database with the same key', () async {
    final first = await boot() as BootReady;
    await first.database.settingsDao.set('k', 'v');
    await first.database.close();
    final second = await boot() as BootReady;
    expect(await second.database.settingsDao.get('k'), 'v');
    await second.database.close();
  });

  test('the temp folder is swept at start', () async {
    final leftover = temp.newFile('jpg')..writeAsStringSync('old');
    final result = await boot();
    expect(leftover.existsSync(), isFalse);
    await (result as BootReady).database.close();
  });

  test('a locked vault gives BootLocked and opens no database', () async {
    await vault.createInitial();
    await vault.enableLock('1234', withBiometric: true);
    final result = await boot();
    expect(result, isA<BootLocked>());
    expect((result as BootLocked).biometricAvailable, isTrue);
    expect(dbFile.existsSync(), isFalse);
  });

  test('a vault read error is fatal with E-KEY-201', () async {
    vaultStore.readError = PlatformException(code: 'x');
    final result = await boot();
    expect(result, isA<BootFatal>());
    expect((result as BootFatal).error.code, 'E-KEY-201');
    expect(dbFile.existsSync(), isFalse);
  });

  test('a SQLite build without a cipher is fatal with E-DB-101', () async {
    final result = await bootApp(
      vault: vault,
      temp: temp,
      databaseFile: () async => dbFile,
      openDatabase: (file, key) async => throw const AppError.cipherMissing(),
    );
    expect((result as BootFatal).error.code, 'E-DB-101');
    expect(dbFile.existsSync(), isFalse);
  });

  test('an unexpected error is fatal with E-GEN-901', () async {
    final result = await bootApp(
      vault: vault,
      temp: temp,
      databaseFile: () async => dbFile,
      openDatabase: (file, key) async => throw StateError('boom'),
    );
    expect((result as BootFatal).error.code, 'E-GEN-901');
  });
}
