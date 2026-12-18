import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_info.dart';
import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import 'data/backup_export_service.dart';
import 'data/backup_output.dart';
import 'data/backup_serializer.dart';
import 'data/import_service.dart';
import 'data/restore_gateway.dart';
import 'data/storage_space.dart';
import 'domain/backup_rules.dart';

/// The free space of the phone; tests replace it.
final storageSpaceProvider = Provider<StorageSpace>(
  (ref) => const ChannelStorageSpace(),
);

/// The save dialog and the share sheet; tests replace it.
final backupOutputProvider = Provider<BackupOutput>(
  (ref) => PluginBackupOutput(ref.watch(externalActivityGuardProvider)),
);

/// Makes backups of the open database; tests replace it.
final backupExportServiceProvider = Provider<BackupExportService>(
  (ref) => BackupExportService(
    serializer: BackupSerializer(ref.watch(databaseProvider)),
    space: ref.watch(storageSpaceProvider),
    temp: ref.watch(tempFilesProvider),
    clock: ref.watch(clockProvider),
    appVersion: appVersion,
  ),
);

/// Applies a backup to the open database; tests replace it.
final importServiceProvider = Provider<ImportService>(
  (ref) => ImportService(
    db: ref.watch(databaseProvider),
    space: ref.watch(storageSpaceProvider),
    databaseFile: ref.watch(databaseFileProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// What the restore screens do outside themselves; tests replace it. It does
/// not watch the database: a restore from the "data can't be unlocked" screen
/// starts without one.
final restoreGatewayProvider = Provider<RestoreGateway>(
  (ref) => AppRestoreGateway(
    guard: ref.watch(externalActivityGuardProvider),
    temp: ref.watch(tempFilesProvider),
    space: ref.watch(storageSpaceProvider),
    databaseFile: ref.watch(databaseFileProvider),
    importer: () => ref.read(importServiceProvider),
  ),
);

/// What a backup made now would hold. It is read each time the backup screen
/// starts over.
final backupOverviewProvider = FutureProvider.autoDispose<BackupOverview>(
  (ref) => ref.watch(backupExportServiceProvider).overview(),
);
