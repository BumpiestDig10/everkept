import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/bio_probe_gateway.dart';
import 'package:integration_test/integration_test.dart';

/// The result the owner expects, passed on the command line (Q-27).
const _expected = String.fromEnvironment('HJ_EXPECT_PROBE');

/// IT-10 (Q-26, Q-27): calls the real `bio_probe` channel twice. Each call must
/// return `ok`, `refused` or `unknown` without throwing and without any prompt,
/// both calls must agree, and the result must equal `HJ_EXPECT_PROBE`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('IT-10 the silent fingerprint check answers twice the same', (
    tester,
  ) async {
    if (_expected.isEmpty) {
      fail(
        'HJ_EXPECT_PROBE is missing. Run with '
        '--dart-define=HJ_EXPECT_PROBE=<ok|refused|unknown>.',
      );
    }
    const gateway = ChannelBioProbeGateway();
    final first = await gateway.check();
    final second = await gateway.check();
    expect(BioProbeResult.values, contains(first));
    expect(second, first, reason: 'the two calls disagree');
    expect(
      first.name,
      _expected,
      reason: 'bio_probe returned "${first.name}", expected "$_expected"',
    );
  });
}
