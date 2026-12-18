import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import '../attachments/domain/record_attachment.dart';
import '../attachments/providers.dart';
import 'data/doses_repository.dart';
import 'data/medicines_repository.dart';
import 'domain/dose.dart';
import 'domain/medicine.dart';

/// The medicines repository on the open database. It is rebuilt (and every
/// provider below it dropped) when the journal locks.
final medicinesRepositoryProvider = Provider<MedicinesRepository>(
  (ref) => DriftMedicinesRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
    ref.watch(attachmentsRepositoryProvider),
  ),
);

/// The doses repository on the open database.
final dosesRepositoryProvider = Provider<DosesRepository>(
  (ref) => DriftDosesRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
    ref.watch(attachmentsRepositoryProvider),
  ),
);

/// The medicines of a profile, newest first.
final medicineListProvider = StreamProvider.family<List<Medicine>, String>(
  (ref, profileId) =>
      ref.watch(medicinesRepositoryProvider).watchList(profileId),
);

/// One medicine by id (also when it is in the bin).
final medicineByIdProvider = StreamProvider.family<Medicine?, String>(
  (ref, id) => ref.watch(medicinesRepositoryProvider).watchById(id),
);

/// The saved attachments of a medicine.
final medicineAttachmentsProvider =
    StreamProvider.family<List<RecordAttachment>, String>(
      (ref, id) => ref.watch(medicinesRepositoryProvider).watchAttachments(id),
    );

/// The doses of a profile, newest first.
final doseListProvider = StreamProvider.family<List<Dose>, String>(
  (ref, profileId) => ref.watch(dosesRepositoryProvider).watchList(profileId),
);

/// One dose by id (also when it is in the bin).
final doseByIdProvider = StreamProvider.family<Dose?, String>(
  (ref, id) => ref.watch(dosesRepositoryProvider).watchById(id),
);

/// The saved attachments of a dose.
final doseAttachmentsProvider =
    StreamProvider.family<List<RecordAttachment>, String>(
      (ref, id) => ref.watch(dosesRepositoryProvider).watchAttachments(id),
    );

/// The newest doses of one medicine (its detail screen).
final dosesOfMedicineProvider = FutureProvider.autoDispose
    .family<List<Dose>, String>(
      (ref, medicineId) =>
          ref.watch(dosesRepositoryProvider).dosesOfMedicine(medicineId),
    );
