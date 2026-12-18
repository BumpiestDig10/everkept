import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart';
import '../../core/security/security_providers.dart';
import 'data/profiles_repository.dart';
import 'domain/profile_rules.dart';

/// The profiles repository on the open database. It is rebuilt (and every
/// provider below it dropped) when the journal locks.
final profilesRepositoryProvider = Provider<ProfilesRepository>(
  (ref) => DriftProfilesRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
  ),
);

/// The profiles that are not in the bin, oldest first.
final profilesProvider = StreamProvider<List<Profile>>(
  (ref) => ref.watch(profilesRepositoryProvider).watchActive(),
);

/// The id of the active profile, or null when none is left
/// (`04_ARCHITECTURE.md` §6; stored in the `settings` table).
final activeProfileIdProvider = StreamProvider<String?>(
  (ref) => ref.watch(profilesRepositoryProvider).watchActiveId(),
);

/// One profile by id (null when it does not exist or is in the bin).
final profileByIdProvider = FutureProvider.family<Profile?, String>(
  (ref, id) => ref.watch(profilesRepositoryProvider).byId(id),
);
