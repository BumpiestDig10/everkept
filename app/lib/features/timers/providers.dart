import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import '../../core/time/time_providers.dart';
import '../profiles/providers.dart';
import 'data/timer_service.dart';
import 'domain/timer_models.dart';

/// The timer service on the open database. It is rebuilt (and every provider
/// below it dropped) when the journal locks.
final timerServiceProvider = Provider<TimerService>(
  (ref) => TimerService(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
    () => ref.read(displayZoneProvider.future),
  ),
);

/// All running activities and symptoms of the active profile (F-18, PD-18).
final runningTimersProvider = StreamProvider<List<RunningTimer>>((ref) async* {
  final profileId = await ref.watch(activeProfileIdProvider.future);
  if (profileId == null) {
    yield const [];
    return;
  }
  yield* ref.watch(timerServiceProvider).watchRunning(profileId);
});
