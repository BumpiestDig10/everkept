import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/app_lock_controller.dart';
import '../../core/security/security_providers.dart';
import 'data/labels_repository.dart';
import 'domain/label.dart';

/// The labels repository on the open database. It is rebuilt (and every
/// provider below it dropped) when the journal locks.
final labelsRepositoryProvider = Provider<LabelsRepository>(
  (ref) => DriftLabelsRepository(
    ref.watch(databaseProvider),
    ref.read(clockProvider),
  ),
);

/// The saved labels of one kind, A–Z. They are shared by all profiles.
final labelsProvider = StreamProvider.family<List<Label>, LabelType>(
  (ref, type) => ref.watch(labelsRepositoryProvider).watch(type),
);
