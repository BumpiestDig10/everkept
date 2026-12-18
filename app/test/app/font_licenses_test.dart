import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/font_licenses.dart';

void main() {
  // WT-ABOUT-02 (licence part): the licence list holds both bundled fonts with
  // the SIL Open Font License text from assets/fonts/.
  test('WT-ABOUT-02 the licence list names Noto Sans and Noto Sans Symbols '
      'with the OFL text', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFontLicenses();
    final byPackage = <String, String>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        if (fontLicenseAssets.containsKey(package)) {
          byPackage[package] = entry.paragraphs.map((p) => p.text).join('\n');
        }
      }
    }
    expect(byPackage.keys, containsAll(['Noto Sans', 'Noto Sans Symbols']));
    for (final text in byPackage.values) {
      expect(text, contains('SIL OPEN FONT LICENSE Version 1.1'));
    }
    expect(byPackage['Noto Sans'], contains('Noto Project Authors'));
  });
}
