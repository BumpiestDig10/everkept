import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/security/security_providers.dart';
import '../attachments/domain/record_attachment.dart';
import '../attachments/providers.dart';
import 'data/activities_repository.dart';
import 'domain/activity.dart';

/// The activities repository on the open database. It is rebuilt (and every
/// provider below it dropped) when the journal locks.
final activitiesRepositoryProvider = Provider<ActivitiesRepository>(
  (ref) => DriftActivitiesRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
    ref.watch(attachmentsRepositoryProvider),
  ),
);

/// The activities of a profile, newest first.
final activityListProvider = StreamProvider.family<List<ActivityEntry>, String>(
  (ref, profileId) =>
      ref.watch(activitiesRepositoryProvider).watchList(profileId),
);

/// One activity by id (also when it is in the bin).
final activityByIdProvider = StreamProvider.family<ActivityEntry?, String>(
  (ref, id) => ref.watch(activitiesRepositoryProvider).watchById(id),
);

/// The saved attachments of an activity.
final activityAttachmentsProvider =
    StreamProvider.family<List<RecordAttachment>, String>(
      (ref, id) => ref.watch(activitiesRepositoryProvider).watchAttachments(id),
    );
