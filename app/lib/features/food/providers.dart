import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import '../attachments/domain/record_attachment.dart';
import '../attachments/providers.dart';
import 'data/food_repository.dart';
import 'domain/food_entry.dart';

/// The food repository on the open database. It is rebuilt (and every
/// provider below it dropped) when the journal locks.
final foodRepositoryProvider = Provider<FoodRepository>(
  (ref) => DriftFoodRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
    ref.watch(attachmentsRepositoryProvider),
  ),
);

/// The food and drink entries of a profile, newest first.
final foodListProvider = StreamProvider.family<List<FoodEntry>, String>(
  (ref, profileId) => ref.watch(foodRepositoryProvider).watchList(profileId),
);

/// One entry by id (also when it is in the bin).
final foodByIdProvider = StreamProvider.family<FoodEntry?, String>(
  (ref, id) => ref.watch(foodRepositoryProvider).watchById(id),
);

/// The saved attachments of an entry.
final foodAttachmentsProvider =
    StreamProvider.family<List<RecordAttachment>, String>(
      (ref, id) => ref.watch(foodRepositoryProvider).watchAttachments(id),
    );
