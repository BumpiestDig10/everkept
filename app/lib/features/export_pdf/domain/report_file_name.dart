final RegExp _notAllowed = RegExp('[^A-Za-z0-9_-]');

/// The PDF's file name (PD-15, owner Q-57):
/// `Everkept_<ProfileName>_<from>_to_<to>.pdf`. Of the profile name only
/// ASCII letters, digits, `-` and `_` are kept; if nothing is left (e.g. a
/// Hindi-only name), `Profile` is used. [fromDate] and [toDate] are the first
/// and last day of the report as `YYYY-MM-DD`.
String reportFileName({
  required String profileName,
  required String fromDate,
  required String toDate,
}) {
  final kept = profileName.replaceAll(_notAllowed, '');
  final name = kept.isEmpty ? 'Profile' : kept;
  return 'Everkept_${name}_${fromDate}_to_$toDate.pdf';
}
