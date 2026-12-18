import '../../../l10n/app_localizations.dart';

const int _kilobyte = 1024;
const int _megabyte = 1024 * 1024;

/// A size such as "12 KB" or "3.4 MB", rounded up, so it is never shown
/// smaller than it is.
String backupSizeText(AppLocalizations texts, int bytes) {
  if (bytes < _megabyte) {
    return texts.backup_sizeKb((bytes / _kilobyte).ceil());
  }
  final tenths = (bytes * 10 / _megabyte).ceil();
  return texts.backup_sizeMb('${tenths ~/ 10}.${tenths % 10}');
}
