import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// The bundled fonts and the licence text of each, shown by `showLicensePage`
/// (owner Q-104; the SIL Open Font License asks that the text travels with the
/// font).
const fontLicenseAssets = <String, String>{
  'Noto Sans': 'assets/fonts/OFL.txt',
  'Noto Sans Symbols': 'assets/fonts/OFL-NotoSansSymbols.txt',
};

/// Adds the bundled font licences to Flutter's licence registry. Call it once
/// at start, before `runApp`. The texts are read only when the Licences page
/// is opened.
void registerFontLicenses({AssetBundle? bundle}) {
  final source = bundle ?? rootBundle;
  fontLicenseAssets.forEach((name, asset) {
    LicenseRegistry.addLicense(() async* {
      final text = await source.loadString(asset);
      yield LicenseEntryWithLineBreaks([name], text);
    });
  });
}
