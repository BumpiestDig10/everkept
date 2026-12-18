import '../../../core/time/local_date.dart';

/// A profile as the screens see it.
final class Profile {
  /// Creates a profile.
  const Profile({
    required this.id,
    required this.name,
    this.dateOfBirth,
    this.doctorNotes,
  });

  /// The profile id (UUID v4).
  final String id;

  /// The display name.
  final String name;

  /// Date of birth as `YYYY-MM-DD`, or null.
  final String? dateOfBirth;

  /// "Notes for doctor", or null.
  final String? doctorNotes;
}

/// The checked values of the profile form, ready to be saved.
final class ProfileInput {
  /// Creates an input. [name] is already trimmed.
  const ProfileInput({required this.name, this.dateOfBirth, this.doctorNotes});

  /// The trimmed display name.
  final String name;

  /// Date of birth as `YYYY-MM-DD`, or null.
  final String? dateOfBirth;

  /// "Notes for doctor", or null.
  final String? doctorNotes;
}

/// Why a profile name was refused (PD-01).
enum ProfileNameError {
  /// Empty or only spaces: the one required field of the app.
  required,

  /// More than 40 characters.
  tooLong,

  /// A character that is not a letter, or two spaces in a row.
  invalidCharacters,
}

/// The result of checking a name.
final class ProfileNameResult {
  /// A valid name, trimmed.
  const ProfileNameResult.valid(String this.name) : error = null;

  /// A refused name.
  const ProfileNameResult.invalid(ProfileNameError this.error) : name = null;

  /// The trimmed name, or null when it was refused.
  final String? name;

  /// Why it was refused, or null when it is valid.
  final ProfileNameError? error;

  /// True when the name can be saved.
  bool get isValid => error == null;
}

/// The profile rules of PD-01 (owner Q-5) and D-40.
abstract final class ProfileRules {
  /// The longest name, counted in Unicode code points.
  static const int maxNameLength = 40;

  /// The longest "Notes for doctor" text, in characters.
  static const int maxNotesLength = 2000;

  // A word starts with a letter and continues with letters, combining marks
  // (e.g. Hindi vowel signs) or the zero-width joiners; words are separated
  // by exactly one ASCII space.
  static final RegExp _word = RegExp(
    r'^\p{L}[\p{L}\p{M}‌‍]*( \p{L}[\p{L}\p{M}‌‍]*)*$',
    unicode: true,
  );

  /// Checks a typed name: spaces at both ends are removed, then it must be 1
  /// to 40 code points of letters with single spaces between words.
  static ProfileNameResult validateName(String raw) {
    final name = raw.trim();
    if (name.isEmpty) {
      return const ProfileNameResult.invalid(ProfileNameError.required);
    }
    if (name.runes.length > maxNameLength) {
      return const ProfileNameResult.invalid(ProfileNameError.tooLong);
    }
    if (!_word.hasMatch(name)) {
      return const ProfileNameResult.invalid(
        ProfileNameError.invalidCharacters,
      );
    }
    return ProfileNameResult.valid(name);
  }

  /// True when a date of birth ([dob], `YYYY-MM-DD`) is valid on [today]
  /// (`YYYY-MM-DD`): a real date that is not in the future. A null date is
  /// valid because it is optional.
  static bool isValidDateOfBirth(String? dob, String today) {
    if (dob == null) return true;
    if (!LocalDate.isValid(dob)) return false;
    return LocalDate.compare(dob, today) <= 0;
  }

  /// True when the notes fit the limit.
  static bool isValidNotes(String? notes) =>
      notes == null || notes.runes.length <= maxNotesLength;
}
