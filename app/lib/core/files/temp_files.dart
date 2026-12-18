import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The one temporary folder of the app (`06_SECURITY.md` §7):
/// `<temp dir>/hj_tmp/`. Camera and picker output, and PDF export files, live
/// here only for a short time; every flow deletes its file in `finally`, and
/// [sweep] empties the folder at app start and on every lock.
class TempFiles {
  /// Creates the helper for the folder [root] (tests pass their own folder).
  TempFiles(this.root, {Random? random}) : _random = random ?? Random.secure();

  /// The helper for `<getTemporaryDirectory()>/hj_tmp/`.
  static Future<TempFiles> create() async {
    final base = await getTemporaryDirectory();
    return TempFiles(Directory(p.join(base.path, 'hj_tmp')));
  }

  /// The temp folder.
  final Directory root;

  final Random _random;

  /// A new random-named file path inside [root] with the extension [ext]
  /// (letters and digits only; no dot needed). The file is not created yet.
  File newFile(String ext) {
    root.createSync(recursive: true);
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    final name = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final clean = ext.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    return File(p.join(root.path, clean.isEmpty ? name : '$name.$clean'));
  }

  /// Deletes [file] if it exists. Use it in `finally` blocks.
  Future<void> delete(File file) async {
    if (await file.exists()) await file.delete();
  }

  /// Deletes everything inside [root] and nothing outside it. The folder itself
  /// stays (it is created when missing).
  Future<void> sweep() async {
    if (!await root.exists()) {
      await root.create(recursive: true);
      return;
    }
    await for (final entity in root.list(followLinks: false)) {
      await entity.delete(recursive: true);
    }
  }
}
