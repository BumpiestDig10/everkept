import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/errors/app_error.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/time/clock.dart';

import '../../helpers/memory_store.dart';

void main() {
  late MemoryStore store;
  late FakeClock clock;
  late LockoutPolicy policy;

  setUp(() {
    store = MemoryStore();
    clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
    policy = LockoutPolicy(store: store, clock: clock);
  });
  Future<LockoutStatus> fail(int times) async {
    var status = LockoutStatus.clear;
    for (var i = 0; i < times; i++) {
      status = await policy.recordFailure();
    }
    return status;
  }

  test('UT-LOCK-01 failures 1 to 4 have no wait', () async {
    for (var i = 1; i <= 4; i++) {
      final status = await policy.recordFailure();
      expect(status.failCount, i);
      expect(status.remaining, Duration.zero);
      expect(status.isLocked, isFalse);
    }
  });

  test('UT-LOCK-02 the wait grows from 5 failures on', () {
    expect(LockoutPolicy.waitAfterFailures(5), const Duration(seconds: 30));
    expect(LockoutPolicy.waitAfterFailures(6), const Duration(seconds: 60));
    expect(LockoutPolicy.waitAfterFailures(7), const Duration(seconds: 300));
    expect(LockoutPolicy.waitAfterFailures(8), const Duration(seconds: 900));
    for (final n in [9, 10, 15]) {
      expect(LockoutPolicy.waitAfterFailures(n), const Duration(seconds: 3600));
    }
  });

  test('UT-LOCK-02 the wait counts down with the clock', () async {
    final status = await fail(5);
    expect(status.remaining, const Duration(seconds: 30));
    expect(status.isLocked, isTrue);
    clock.advance(const Duration(seconds: 10));
    expect((await policy.status()).remaining, const Duration(seconds: 20));
    clock.advance(const Duration(seconds: 20));
    final done = await policy.status();
    expect(done.isLocked, isFalse);
    expect(done.failCount, 5);
  });

  test('UT-LOCK-03 a success resets the counter', () async {
    await fail(6);
    await policy.recordSuccess();
    final status = await policy.status();
    expect(status.failCount, 0);
    expect(status.isLocked, isFalse);
    expect(store.data, isEmpty);
    expect((await policy.recordFailure()).failCount, 1);
  });

  test('UT-LOCK-04 the state persists across a new policy object', () async {
    await fail(7);
    final reloaded = LockoutPolicy(store: store, clock: clock);
    final status = await reloaded.status();
    expect(status.failCount, 7);
    expect(status.remaining, const Duration(minutes: 5));
  });

  test('UT-LOCK-05 the clock moving backwards restarts the wait', () async {
    await fail(5);
    clock.advance(const Duration(seconds: 25));
    expect((await policy.status()).remaining, const Duration(seconds: 5));
    clock.set(DateTime.utc(2026, 11, 17, 8));
    final status = await policy.status();
    expect(status.remaining, const Duration(seconds: 30));
    clock.advance(const Duration(seconds: 31));
    expect((await policy.status()).isLocked, isFalse);
  });

  test('UT-LOCK-06 a success during a lockout resets it', () async {
    await fail(8);
    expect((await policy.status()).isLocked, isTrue);
    await policy.recordSuccess();
    final status = await policy.status();
    expect(status.isLocked, isFalse);
    expect(status.failCount, 0);
  });

  test('a store that cannot be read gives E-KEY-201', () async {
    store.readError = StateError('boom');
    await expectLater(
      policy.status(),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'E-KEY-201')),
    );
  });

  test('a store that cannot be written gives E-KEY-202', () async {
    store.writeError = StateError('boom');
    await expectLater(
      policy.recordFailure(),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'E-KEY-202')),
    );
  });

  test('a damaged stored value counts as no failures', () async {
    store.data['lock_fail_count'] = 'abc';
    expect((await policy.status()).failCount, 0);
  });
}
