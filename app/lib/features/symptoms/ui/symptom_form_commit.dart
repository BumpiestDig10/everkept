import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../attachments/domain/record_attachment.dart';
import '../../timers/domain/timer_models.dart';
import '../../timers/providers.dart';
import '../domain/symptom.dart';
import '../providers.dart';

/// Writes the symptom form's result (`02_FEATURES.md` §9): a new symptom, a
/// changed one, or, with [startNew] ("Stop it and start new", Q-47), the
/// changed one saved as stopped plus a new running symptom with the same
/// description and body area, in one transaction through `TimerService`.
/// Returns the id of the new running symptom, or `null` when none started.
Future<String?> commitSymptom(
  WidgetRef ref, {
  required SymptomRecord? initial,
  required String? profileId,
  required SymptomInput value,
  required AttachmentChanges changes,
  required bool startNew,
}) async {
  final repository = ref.read(symptomsRepositoryProvider);
  if (startNew && initial != null) {
    return ref
        .read(timerServiceProvider)
        .stopAndStartNew(
          TimerRecordType.symptom,
          TimerInput(
            profileId: initial.profileId,
            description: value.description,
            bodyArea: value.bodyArea,
          ),
          stoppedId: initial.id,
          saveStopped: () async {
            await repository.update(initial.id, value, changes: changes);
          },
        );
  }
  if (initial == null) {
    await repository.create(profileId!, value, changes: changes);
  } else {
    await repository.update(initial.id, value, changes: changes);
  }
  return null;
}
