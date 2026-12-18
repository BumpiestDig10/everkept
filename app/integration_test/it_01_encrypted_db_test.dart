import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/secure_key_value_store.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'IT-01 the DB file exists and its header is not plaintext SQLite',
    (tester) async {
      final vault = MasterKeyVault(
        vault: PluginKeyValueStore.vault(),
        bio: PluginKeyValueStore.bio(
          promptTitle: 'Test title',
          promptCancel: 'Test cancel',
        ),
      );
      final result = await bootApp(
        vault: vault,
        temp: await TempFiles.create(),
        databaseFile: defaultDatabaseFile,
      );
      // The app must have started with the lock off on a fresh install.
      expect(result, isA<BootReady>());
      await (result as BootReady).database.close();

      final file = await defaultDatabaseFile();
      expect(file.existsSync(), isTrue);
      final header = file.readAsBytesSync().sublist(0, 16);
      final plain = 'SQLite format 3\u0000'.codeUnits;
      expect(header, isNot(plain));
      expect(String.fromCharCodes(header), isNot(contains('SQLite format')));
    },
  );
}
