import 'package:flutter/services.dart';

/// Asks Android to clear all of the app's private data (the erase fallback of
/// `06_SECURITY.md` §2.4, owner Q-24).
abstract interface class AppDataGateway {
  /// Clears every file, database and setting of this app, like Android
  /// Settings → Apps → Everkept → Storage → Clear storage. On success
  /// Android closes the app, so the call may never return. Returns `false` when
  /// Android refuses.
  Future<bool> clearAll();
}

/// [AppDataGateway] over the `app_data` method channel of `MainActivity`.
class ChannelAppDataGateway implements AppDataGateway {
  /// Creates the gateway.
  const ChannelAppDataGateway();

  static const MethodChannel _channel = MethodChannel(
    'com.healthjournal.app/app_data',
  );

  @override
  Future<bool> clearAll() async =>
      await _channel.invokeMethod<bool>('clearAll') ?? false;
}
