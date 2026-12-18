import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import '../attachments/providers.dart';
import 'data/doctor_visits_repository.dart';
import 'domain/doctor_visit.dart';
import 'domain/visit_medicine.dart';
import '../attachments/domain/record_attachment.dart';

/// The doctor-visits repository on the open database. It is rebuilt (and
/// every provider below it dropped) when the journal locks.
final doctorVisitsRepositoryProvider = Provider<DoctorVisitsRepository>(
  (ref) => DriftDoctorVisitsRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
    ref.watch(attachmentsRepositoryProvider),
  ),
);

/// The visits of a profile, newest first.
final visitListProvider = StreamProvider.family<List<DoctorVisit>, String>(
  (ref, profileId) =>
      ref.watch(doctorVisitsRepositoryProvider).watchList(profileId),
);

/// One visit by id (also when it is in the bin).
final visitByIdProvider = StreamProvider.family<DoctorVisit?, String>(
  (ref, id) => ref.watch(doctorVisitsRepositoryProvider).watchById(id),
);

/// The saved attachments of a visit.
final visitAttachmentsProvider =
    StreamProvider.family<List<RecordAttachment>, String>(
      (ref, id) =>
          ref.watch(doctorVisitsRepositoryProvider).watchAttachments(id),
    );

/// The medicines prescribed at a visit (read-only list on the detail screen).
final visitMedicinesProvider = FutureProvider.autoDispose
    .family<List<VisitMedicine>, String>(
      (ref, id) =>
          ref.watch(doctorVisitsRepositoryProvider).medicinesOfVisit(id),
    );
