import 'dart:io';

/// The project folder (tests run with the app folder as the working directory).
final Directory projectDir = Directory.current;

/// A Dart source file with its path (using `/`) relative to [projectDir].
class SourceFile {
  /// Creates a source file entry.
  SourceFile(this.path, this.lines);

  /// Path relative to the project folder, with `/` separators.
  final String path;

  /// The file's lines.
  final List<String> lines;
}

/// Reads every `.dart` file under [folders] (relative to the project folder).
/// Missing folders are skipped. Files in [exclude] (by path) are left out.
List<SourceFile> readDartFiles(
  List<String> folders, {
  bool Function(String path)? exclude,
}) {
  final result = <SourceFile>[];
  for (final folder in folders) {
    final dir = Directory('${projectDir.path}/$folder');
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final relative = entity.path
          .substring(projectDir.path.length + 1)
          .replaceAll(r'\', '/');
      if (exclude != null && exclude(relative)) continue;
      result.add(SourceFile(relative, entity.readAsLinesSync()));
    }
  }
  return result;
}

/// True for the generated localization files (DEP-EX-01).
bool isGeneratedL10n(String path) =>
    path.startsWith('lib/l10n/app_localizations') && path.endsWith('.dart');

/// Returns `path:line` for every line of [files] that matches [pattern],
/// skipping lines that start with `//`.
List<String> findMatches(List<SourceFile> files, RegExp pattern) {
  final hits = <String>[];
  for (final file in files) {
    for (var i = 0; i < file.lines.length; i++) {
      final line = file.lines[i];
      if (line.trimLeft().startsWith('//')) continue;
      if (pattern.hasMatch(line)) hits.add('${file.path}:${i + 1}');
    }
  }
  return hits;
}
