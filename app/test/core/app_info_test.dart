import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/app_info.dart';

void main() {
  test('UT-INFO-01 appVersion equals the version in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final line = RegExp(
      r'^version:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(line, isNotNull, reason: 'pubspec.yaml has no version: line');
    final expected = line!.group(1)!;

    // If this fails, Flutter did not fill appBuildName / appBuildNumber:
    // stop and ask, never hard-code the version (Q-31).
    expect(appVersion, expected);
    final parts = appVersionParts!;
    expect('${parts.name}+${parts.number}', expected);
  });
}
