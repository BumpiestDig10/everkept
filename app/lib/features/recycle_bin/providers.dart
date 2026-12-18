import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart';
import '../../core/security/security_providers.dart';
import 'data/bin_repository.dart';
import 'domain/bin_entry.dart';

/// The bin repository on the open database. It is rebuilt (and every provider
/// below it dropped) when the journal locks.
final binRepositoryProvider = Provider<BinRepository>(
  (ref) =>
      DriftBinRepository(ref.watch(databaseProvider), ref.read(clockProvider)),
);

/// The things in the bin, newest deletion first. Invalidate it after changing
/// the bin.
final binEntriesProvider = FutureProvider.autoDispose<List<BinEntry>>(
  (ref) => ref.watch(binRepositoryProvider).list(),
);

/// True when the bin holds a deleted profile (for the "create profile"
/// screen, owner Q-29).
final hasDeletedProfileProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(binRepositoryProvider).hasDeletedProfile(),
);
