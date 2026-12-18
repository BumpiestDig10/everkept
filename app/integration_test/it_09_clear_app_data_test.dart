import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/app_data_gateway.dart';
import 'package:integration_test/integration_test.dart';

/// IT-09 (owner, Q-24). Run by the owner on a debug build holding only fake
/// data, then follow MT-LOCK-14. Android closes the app when the call works,
/// so the test run ends abruptly without a result. That is expected.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('IT-09 the real clearAll channel call clears the app data', (
    tester,
  ) async {
    final cleared = await const ChannelAppDataGateway().clearAll();
    // Only reached when Android refused: then nothing was cleared.
    expect(cleared, isTrue, reason: 'Android refused to clear the app data');
  });
}
