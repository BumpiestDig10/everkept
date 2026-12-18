import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_change_detector.dart';
import 'package:health_journal/features/onboarding/data/onboarding_repository.dart';
import 'package:health_journal/features/onboarding/providers.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/profiles/providers.dart';
import 'package:health_journal/features/recycle_bin/providers.dart';

import 'fake_bin_repository.dart';
import 'fake_profiles_repository.dart';

/// An in-memory [OnboardingRepository].
class FakeOnboardingRepository implements OnboardingRepository {
  /// Creates the fake; [done] is the stored `onboarding_done` flag.
  FakeOnboardingRepository({this._done = false});

  bool _done;
  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );

  /// The current flag.
  bool get done => _done;

  /// How often [markDone] was called.
  int marks = 0;

  @override
  Stream<bool> watchDone() async* {
    yield _done;
    await for (final _ in _changes.stream) {
      yield _done;
    }
  }

  @override
  Future<void> markDone() async {
    marks++;
    _done = true;
    _changes.add(null);
  }
}

/// A [ZoneChangeController] that only counts its checks and can start with a
/// pending change, so tests do not read the real device zone or database.
class FakeZoneChange extends ZoneChangeController {
  /// Creates the fake; [initial] is a pending change shown as the state.
  FakeZoneChange([this.initial]);

  /// The change the banner starts with.
  final ZoneChange? initial;

  /// How often [check] ran.
  int checks = 0;

  @override
  ZoneChange? build() => initial;

  @override
  Future<void> check() async => checks++;
}

/// Overrides for tests that start at `/home` and are not about onboarding:
/// onboarding is done and one profile exists. A test that counts purges
/// passes its own [bin] or [zone].
List<Override> onboardedOverrides({
  FakeBinRepository? bin,
  FakeZoneChange? zone,
}) => [
  onboardingRepositoryProvider.overrideWithValue(
    FakeOnboardingRepository(done: true),
  ),
  profilesRepositoryProvider.overrideWithValue(
    FakeProfilesRepository([const Profile(id: 'p0', name: 'Test Person')]),
  ),
  binRepositoryProvider.overrideWithValue(bin ?? FakeBinRepository()),
  zoneChangeProvider.overrideWith(() => zone ?? FakeZoneChange()),
];
