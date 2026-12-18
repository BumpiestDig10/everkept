import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';

void main() {
  ProfileNameError? errorOf(String name) =>
      ProfileRules.validateName(name).error;

  group('UT-VAL-01 profile name (PD-01)', () {
    test('UT-VAL-01 length: 0 and 41 rejected, 1 and 40 accepted', () {
      expect(errorOf(''), ProfileNameError.required);
      expect(errorOf('A' * 41), ProfileNameError.tooLong);
      expect(ProfileRules.validateName('A').isValid, isTrue);
      expect(ProfileRules.validateName('A' * 40).isValid, isTrue);
    });

    test('UT-VAL-01 length is counted in code points, not UTF-16 units', () {
      // 40 Hindi letters are 40 code points (all in the BMP).
      expect(ProfileRules.validateName('क' * 40).isValid, isTrue);
      expect(errorOf('क' * 41), ProfileNameError.tooLong);
    });

    test('UT-VAL-01 spaces at both ends are removed', () {
      final result = ProfileRules.validateName('  Test Person  ');
      expect(result.isValid, isTrue);
      expect(result.name, 'Test Person');
    });

    test('UT-VAL-01 only spaces is the required-field error', () {
      expect(errorOf('     '), ProfileNameError.required);
    });

    test('UT-VAL-01 rejected: two spaces, digits, punctuation, emoji', () {
      for (final bad in [
        'Test  Person',
        'Test1',
        "D'Souza",
        'Anne-Marie',
        'Dr.',
        'Test 😀',
      ]) {
        expect(errorOf(bad), ProfileNameError.invalidCharacters, reason: bad);
      }
    });

    test('UT-VAL-01 accepted: Hindi with vowel signs, accented letters', () {
      expect(ProfileRules.validateName('राहुल शर्मा').isValid, isTrue);
      expect(ProfileRules.validateName('Ünal').isValid, isTrue);
    });

    test('UT-VAL-01 a word starting with a combining mark is rejected', () {
      expect(errorOf('ा'), ProfileNameError.invalidCharacters);
      expect(errorOf('Test ाa'), ProfileNameError.invalidCharacters);
    });

    test('UT-VAL-01 a tab or non-breaking space is not a separator', () {
      expect(errorOf('Test\tPerson'), ProfileNameError.invalidCharacters);
      expect(errorOf('Test\u00A0Person'), ProfileNameError.invalidCharacters);
    });
  });

  group('UT-VAL-02 date of birth', () {
    test('UT-VAL-02 a date in the future is rejected', () {
      expect(
        ProfileRules.isValidDateOfBirth('2026-11-18', '2026-11-17'),
        false,
      );
    });

    test('UT-VAL-02 today, the past and "not set" are accepted', () {
      expect(ProfileRules.isValidDateOfBirth('2026-11-17', '2026-11-17'), true);
      expect(ProfileRules.isValidDateOfBirth('1990-02-03', '2026-11-17'), true);
      expect(ProfileRules.isValidDateOfBirth(null, '2026-11-17'), true);
    });

    test('UT-VAL-02 something that is not a real date is rejected', () {
      expect(
        ProfileRules.isValidDateOfBirth('2026-02-30', '2026-11-17'),
        false,
      );
      expect(ProfileRules.isValidDateOfBirth('soon', '2026-11-17'), false);
    });
  });

  test('notes limit is 2000 characters', () {
    expect(ProfileRules.isValidNotes('a' * 2000), isTrue);
    expect(ProfileRules.isValidNotes('a' * 2001), isFalse);
    expect(ProfileRules.isValidNotes(null), isTrue);
  });
}
