import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/app_error.dart';
import '../logging/log.dart';
import 'security_providers.dart';

/// Switches Android's `FLAG_SECURE` (`04_ARCHITECTURE.md` §10).
abstract interface class SecureWindowGateway {
  /// True blocks screenshots, screen recording and the recent-apps preview.
  Future<void> setSecure(bool secure);
}

/// [SecureWindowGateway] over the `secure_window` method channel that
/// `MainActivity` registers.
class ChannelSecureWindowGateway implements SecureWindowGateway {
  /// Creates the gateway.
  const ChannelSecureWindowGateway();

  static const MethodChannel _channel = MethodChannel(
    'com.healthjournal.app/secure_window',
  );

  @override
  Future<void> setSecure(bool secure) =>
      _channel.invokeMethod<void>(secure ? 'enable' : 'disable');
}

/// The preference key of the screenshot setting (`06` §5, §6).
const String secureWindowPrefKey = 'secure_window_enabled';

/// The channel to `MainActivity`; tests replace it.
final secureWindowGatewayProvider = Provider<SecureWindowGateway>(
  (ref) => const ChannelSecureWindowGateway(),
);

/// The "Block screenshots" setting (D-12). It is on unless the user turned it
/// off. Building it applies the stored value to the window, so reading it once
/// at app start is enough; changing it takes effect at once.
class SecureWindowController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final enabled =
        await ref.read(smallPrefsProvider).getBool(secureWindowPrefKey) ?? true;
    await ref.read(secureWindowGatewayProvider).setSecure(enabled);
    return enabled;
  }

  /// Applies [enabled] to the window and stores it. Throws [AppError]
  /// (E-GEN-901) when either step fails; the old value then stays.
  Future<void> setEnabled(bool enabled) async {
    try {
      await ref.read(secureWindowGatewayProvider).setSecure(enabled);
      await ref.read(smallPrefsProvider).setBool(secureWindowPrefKey, enabled);
    } on Object catch (error) {
      Log.e('secure_window', 'E-GEN-901', error);
      throw const AppError.unexpected();
    }
    state = AsyncData(enabled);
  }
}

/// The screenshot-blocking state; `true` = blocked.
final secureWindowProvider =
    AsyncNotifierProvider<SecureWindowController, bool>(
      SecureWindowController.new,
      retry: (retryCount, error) => null,
    );
