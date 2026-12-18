import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/security/bio_probe_gateway.dart';
import 'package:health_journal/core/security/biometric_support.dart';

class _Probe implements BioProbeGateway {
  _Probe(this.result);

  final BioProbeResult result;
  int calls = 0;

  @override
  Future<BioProbeResult> check() async {
    calls++;
    return result;
  }
}

void main() {
  Future<(FingerprintAvailability, _Probe)> run(
    bool strong,
    BioProbeResult result,
  ) async {
    final probe = _Probe(result);
    final support = LocalAuthBiometricSupport(
      probe: probe,
      hasStrong: () async => strong,
    );
    return (await support.availability(), probe);
  }

  test('WT-LOCK-16 no strong biometrics: the channel is not called', () async {
    final (answer, probe) = await run(false, BioProbeResult.ok);
    expect(answer, FingerprintAvailability.none);
    expect(probe.calls, 0);
  });

  test('WT-LOCK-16 refused is reported as refused', () async {
    final (answer, probe) = await run(true, BioProbeResult.refused);
    expect(answer, FingerprintAvailability.refused);
    expect(probe.calls, 1);
  });

  test('WT-LOCK-16 ok and unknown mean available', () async {
    expect(
      (await run(true, BioProbeResult.ok)).$1,
      FingerprintAvailability.available,
    );
    expect(
      (await run(true, BioProbeResult.unknown)).$1,
      FingerprintAvailability.available,
    );
  });

  test('WT-LOCK-16 nothing is remembered between calls', () async {
    final probe = _Probe(BioProbeResult.refused);
    final support = LocalAuthBiometricSupport(
      probe: probe,
      hasStrong: () async => true,
    );
    await support.availability();
    await support.availability();
    expect(probe.calls, 2);
  });
}
