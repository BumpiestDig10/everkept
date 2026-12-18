import 'dart:convert';
import 'dart:typed_data';

final RegExp _encryptEntry = RegExp(r'/Encrypt\s*(\d+\s+\d+\s+R|<<)');

/// True when [pdf] names an encryption dictionary (a password-protected PDF).
///
/// An encrypted PDF names it in its trailer, as `/Encrypt 12 0 R` or
/// `/Encrypt << … >>`. The renderer's error text is not relied on to tell a
/// protected PDF from a damaged one (Q-60, Q-63). Shared by the viewer and the
/// PDF export.
bool isProtectedPdf(Uint8List pdf) =>
    _encryptEntry.hasMatch(latin1.decode(pdf));
