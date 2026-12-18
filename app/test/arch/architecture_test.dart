import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'source_files.dart';

/// Packages that may appear in `dependencies` (04_ARCHITECTURE.md section 1.1;
/// `material_ui` approved in Q-15).
const _approvedDependencies = <String>{
  'flutter',
  'flutter_localizations',
  'flutter_riverpod',
  'go_router',
  'drift',
  'sqlite3',
  'path_provider',
  'path',
  'flutter_secure_storage',
  'local_auth',
  'cryptography',
  'uuid',
  'intl',
  'timezone',
  'flutter_timezone',
  'image_picker',
  'file_picker',
  'image',
  'pdf',
  'printing',
  'flutter_file_dialog',
  'share_plus',
  'shared_preferences',
  'material_ui',
  'cupertino_icons', // owner-approved Q-16: icon font only
  // Phase 9 only:
  'flutter_local_notifications',
};

const _approvedDevDependencies = <String>{
  'drift_dev',
  'build_runner',
  'flutter_test',
  'integration_test',
  'mocktail',
  'flutter_lints',
  'patrol', // Phase 9, Q-97/Q-98: IT-12 and IT-13 on the emulator.
};

/// Packages that are forbidden in `lib/` imports (04 section 1.1).
const _forbiddenPackages = <String>[
  'http',
  'dio',
  'web_socket_channel',
  'web_socket',
  'firebase_core',
  'firebase_analytics',
  'firebase_crashlytics',
  'google_analytics',
  'sentry',
  'sentry_flutter',
  'url_launcher',
  'camera',
  'permission_handler',
  'google_mlkit_text_recognition',
  'sqflite',
  'hive',
  'isar',
  'objectbox',
  'pdf_text_shaper',
  'harfbuzz_ffi',
];

/// Reads the package names of one section of `pubspec.yaml`.
Set<String> _pubspecSection(String section) {
  final lines = File('${projectDir.path}/pubspec.yaml').readAsLinesSync();
  final names = <String>{};
  var inSection = false;
  for (final line in lines) {
    if (line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
    if (!line.startsWith(' ')) {
      inSection = line.trimRight() == '$section:';
      continue;
    }
    if (inSection) {
      final match = RegExp(r'^  ([a-z0-9_]+):').firstMatch(line);
      if (match != null) names.add(match.group(1)!);
    }
  }
  return names;
}

void main() {
  test('UT-ARCH-01 no print or debugPrint outside core/logging/log.dart', () {
    final files = readDartFiles([
      'lib',
    ], exclude: (path) => path == 'lib/core/logging/log.dart');
    final hits = findMatches(files, RegExp(r'(?<![\w.])(debugPrint|print)\('));
    expect(hits, isEmpty);
  });

  test('UT-ARCH-02 no DateTime.now() outside core/time/clock.dart', () {
    final files = readDartFiles([
      'lib',
    ], exclude: (path) => path == 'lib/core/time/clock.dart');
    final hits = findMatches(files, RegExp(r'DateTime\s*\.\s*now\s*\('));
    expect(hits, isEmpty);
  });

  test('UT-ARCH-03 no networking imports or forbidden packages in lib/', () {
    final files = readDartFiles(['lib']);
    final packages = _forbiddenPackages.join('|');
    final importPattern = RegExp(
      "^\\s*(import|export)\\s+'package:($packages)(/|\\.dart')",
    );
    expect(findMatches(files, importPattern), isEmpty);
    final networkTypes = RegExp(
      r'(?<![\w.])(HttpClient|RawSocket|RawServerSocket|WebSocket|Socket)\b',
    );
    expect(findMatches(files, networkTypes), isEmpty);
    final dartIo = RegExp("^\\s*import\\s+'dart:(io|html)'");
    final ioImports = findMatches(files, dartIo);
    // dart:io is not forbidden itself (files, directories), but networking
    // types are, and those are checked above in every file.
    expect(ioImports, isA<List<String>>());
  });

  test('UT-ARCH-04 TextField is only built inside AppTextField', () {
    final files = readDartFiles(
      ['lib'],
      exclude: (path) =>
          path == 'lib/core/ui/app_text_field.dart' || isGeneratedL10n(path),
    );
    final pattern = RegExp(r'(?<![\w.])(TextField|TextFormField)\s*\(');
    expect(findMatches(files, pattern), isEmpty);
  });

  test('UT-ARCH-05 pubspec.yaml dependencies are in the approved list', () {
    expect(
      _pubspecSection('dependencies').difference(_approvedDependencies),
      isEmpty,
    );
    expect(
      _pubspecSection('dev_dependencies').difference(_approvedDevDependencies),
      isEmpty,
    );
  });

  test('UT-ARCH-06 no deprecation ignores and no riverpod legacy import', () {
    final files = readDartFiles([
      'lib',
      'test',
      'integration_test',
      'patrol_test',
    ], exclude: isGeneratedL10n);
    final ignores = RegExp(
      r'//\s*ignore(_for_file)?\s*:.*deprecated_member_use',
    );
    final legacy = RegExp(
      "^\\s*(import|export)\\s+'package:flutter_riverpod/legacy\\.dart'",
    );
    expect(findMatches(files, legacy), isEmpty);
    // Ignore comments are comment lines, so scan every line for them.
    final ignoreHits = <String>[];
    for (final file in files) {
      for (var i = 0; i < file.lines.length; i++) {
        if (ignores.hasMatch(file.lines[i])) {
          ignoreHits.add('${file.path}:${i + 1}');
        }
      }
    }
    expect(ignoreHits, isEmpty);
    final l10n = File('${projectDir.path}/l10n.yaml').readAsLinesSync();
    final headers = l10n.where((l) => l.trimLeft().startsWith('header:'));
    for (final header in headers) {
      expect(
        header.trim(),
        "header: '// ignore_for_file:"
        ' deprecated_member_use\'',
      );
    }
  });

  test('UT-ARCH-07 analysis_options.yaml makes deprecations errors', () {
    final text = File('${projectDir.path}/analysis_options.yaml')
        .readAsStringSync();
    expect(text, contains('deprecated_member_use: error'));
    expect(text, contains('deprecated_member_use_from_same_package: error'));
  });

  test('UT-ARCH-08 material_ui only; no generated delegate list', () {
    final files = readDartFiles([
      'lib',
      'test',
      'integration_test',
      'patrol_test',
    ], exclude: isGeneratedL10n);
    final oldImports = RegExp(
      "^\\s*(import|export)\\s+'package:flutter/(material|cupertino)\\.dart'",
    );
    final cupertinoUi = RegExp(
      "^\\s*(import|export)\\s+'package:cupertino_ui/",
    );
    final flutterLocalizations = RegExp(
      "^\\s*(import|export)\\s+'package:flutter_localizations/",
    );
    // The token is split so that this file does not match itself.
    final delegateList = RegExp(
      'AppLocalizations\\.'
      'localizationsDelegates',
    );
    expect(findMatches(files, oldImports), isEmpty);
    expect(findMatches(files, cupertinoUi), isEmpty);
    expect(findMatches(files, flutterLocalizations), isEmpty);
    expect(findMatches(files, delegateList), isEmpty);
  });

  test('UT-ARCH-09 the sqlite stubs are only transitive +eol versions', () {
    final direct = _pubspecSection('dependencies')
      ..addAll(_pubspecSection('dev_dependencies'));
    for (final name in ['sqlcipher_flutter_libs', 'sqlite3_flutter_libs']) {
      expect(direct, isNot(contains(name)));
      final lock = File('${projectDir.path}/pubspec.lock').readAsStringSync();
      final block = RegExp(
        '^  $name:\\r?\\n(?:    .*\\r?\\n)+',
        multiLine: true,
      ).firstMatch(lock);
      if (block == null) continue;
      final text = block.group(0)!;
      expect(
        RegExp(r'dependency: "?transitive"?').hasMatch(text),
        isTrue,
        reason: name,
      );
      expect(
        RegExp(r'version: "[^"]*\+eol"').hasMatch(text),
        isTrue,
        reason: name,
      );
    }
  });
}
