import 'package:flutter/services.dart';

import '../../../core/logging/log.dart';

/// Tells how much space the app may still use (`06_SECURITY.md` §4.4).
abstract interface class StorageSpace {
  /// The bytes the app may use on the storage that holds the folder [path],
  /// or `null` when the phone can't tell. A caller then goes on: a full
  /// storage still fails with E-BAK-604 later (owner, Q-66).
  Future<int?> allocatableBytes(String path);
}

/// [StorageSpace] over the `storage` channel of `MainActivity`
/// (`04_ARCHITECTURE.md` §10).
class ChannelStorageSpace implements StorageSpace {
  /// Creates the reader.
  const ChannelStorageSpace();

  static const MethodChannel _channel = MethodChannel(
    'com.healthjournal.app/storage',
  );

  @override
  Future<int?> allocatableBytes(String path) async {
    try {
      return await _channel.invokeMethod<int>('allocatableBytes', {
        'path': path,
      });
    } on PlatformException catch (error) {
      Log.e('backup', 'E-GEN-901', error);
      return null;
    } on MissingPluginException catch (error) {
      Log.e('backup', 'E-GEN-901', error);
      return null;
    }
  }
}
