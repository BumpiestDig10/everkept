import 'package:flutter/services.dart';

/// The app's version name and build number, as Flutter's own constants hold
/// them (`appBuildName`, `appBuildNumber`): the Flutter tool fills them from
/// the `version:` line of `pubspec.yaml` in every build, run and test, so the
/// version is written in one place only (owner, Q-31). `null` when either
/// constant is not set.
({String name, String number})? get appVersionParts {
  final name = appBuildName;
  final number = appBuildNumber;
  if (name == null || number == null) return null;
  return (name: name, number: number);
}

/// The app version as `<name>+<number>`, for example `0.90.0+1`, or `unknown`
/// when Flutter does not provide it. Phase 8 puts it in the backup header.
String get appVersion {
  final parts = appVersionParts;
  return parts == null ? 'unknown' : '${parts.name}+${parts.number}';
}
