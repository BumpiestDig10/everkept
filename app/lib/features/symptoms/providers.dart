import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import '../attachments/domain/record_attachment.dart';
import '../attachments/providers.dart';
import 'data/symptoms_repository.dart';
import 'domain/symptom.dart';

/// The symptoms repository on the open database. It is rebuilt (and every
/// provider below it dropped) when the journal locks.
final symptomsRepositoryProvider = Provider<SymptomsRepository>(
  (ref) => DriftSymptomsRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
    ref.watch(attachmentsRepositoryProvider),
  ),
);

/// The symptoms of a profile, newest first.
final symptomListProvider = StreamProvider.family<List<SymptomRecord>, String>(
  (ref, profileId) =>
      ref.watch(symptomsRepositoryProvider).watchList(profileId),
);

/// One symptom by id (also when it is in the bin).
final symptomByIdProvider = StreamProvider.family<SymptomRecord?, String>(
  (ref, id) => ref.watch(symptomsRepositoryProvider).watchById(id),
);

/// The saved attachments of a symptom.
final symptomAttachmentsProvider =
    StreamProvider.family<List<RecordAttachment>, String>(
      (ref, id) => ref.watch(symptomsRepositoryProvider).watchAttachments(id),
    );
