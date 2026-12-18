import 'package:file_picker/file_picker.dart';

import '../../../core/logging/log.dart';

/// The start-up step (`06` §7, owner Q-77): clears the file picker's own
/// cache, so a copy left by a flow that was killed, for example an interrupted
/// restore (EC-BAK-07), never survives a restart. A failure is only logged and
/// never stops the start. Tests pass their own [clear] and [log].
Future<void> clearPickerCache({
  Future<void> Function() clear = FilePicker.clearTemporaryFiles,
  void Function(String area, String code, [Object? error]) log = Log.e,
}) async {
  try {
    await clear();
  } on Object catch (error) {
    log('backup', 'E-GEN-901', error);
  }
}
