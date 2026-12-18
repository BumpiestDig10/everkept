import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/secure_key_value_store.dart';
import 'package:integration_test/integration_test.dart';

/// IT-11 (Q-28, fake data only): builds the real biometric store exactly as the
/// app does and calls `deleteAll()` twice. Both calls must complete without
/// throwing and without any prompt: on a phone that refuses the fingerprint
/// key, on a device without fingerprints, and with a dead `hj_bio` key left by
/// an earlier fingerprint change (before Q-28 these calls failed, `06` §2.1).
///
/// WARNING: this test removes the app's fingerprint slot on that device, so
/// fingerprint unlock must be turned on again afterwards. It never calls
/// `read` or `write`, because they show a prompt.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('IT-11 deleteAll on the biometric store works without a prompt', (
    tester,
  ) async {
    final store = PluginKeyValueStore.bio(
      promptTitle: 'Test title',
      promptCancel: 'Test cancel',
    );
    await store.deleteAll();
    await store.deleteAll();
  });
}
