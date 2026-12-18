import 'package:flutter/services.dart';

import '../../../core/logging/log.dart';

/// What happened when a PDF was handed to another app.
enum OpenPdfResult {
  /// Another app was started with the file.
  opened,

  /// No app on the phone can open PDFs.
  noApp,
}

/// Hands one temp file to the phone's own PDF viewer (`06_SECURITY.md` §7,
/// Q-63). The file must lie in the app's `hj_tmp/` folder.
abstract interface class OpenPdfGateway {
  /// Starts a viewer for the PDF at [path] with read-only access to that one
  /// file. Throws when the call itself fails.
  Future<OpenPdfResult> open(String path);
}

/// [OpenPdfGateway] over the `open_pdf` method channel of `MainActivity`.
class ChannelOpenPdfGateway implements OpenPdfGateway {
  /// Creates the gateway.
  const ChannelOpenPdfGateway();

  static const MethodChannel _channel = MethodChannel(
    'com.healthjournal.app/open_pdf',
  );

  @override
  Future<OpenPdfResult> open(String path) async {
    try {
      final answer = await _channel.invokeMethod<String>('open', {
        'path': path,
      });
      return answer == 'noApp' ? OpenPdfResult.noApp : OpenPdfResult.opened;
    } on Object catch (error) {
      Log.e('attachments', 'E-ATT-403', error);
      rethrow;
    }
  }
}
