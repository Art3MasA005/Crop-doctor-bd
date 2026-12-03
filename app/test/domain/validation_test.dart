import 'package:crop_disease_detector/domain/entities/division.dart';
import 'package:crop_disease_detector/domain/validation/auth_form_validator.dart';
import 'package:crop_disease_detector/domain/validation/password_strength.dart';
import 'package:crop_disease_detector/domain/validation/phone_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhoneNumber', () {
    test('accepts the local, 880 and +880 forms of the same number', () {
      for (final input in ['01712345678', '1712345678', '8801712345678', '+880 1712-345678']) {
        expect(PhoneNumber.tryParse(input)?.significant, '1712345678', reason: input);
      }
    });

    test('rejects operator prefixes outside 013-019 and wrong lengths', () {
      for (final input in ['01212345678', '0171234567', '017123456789', '12', '']) {
        expect(PhoneNumber.tryParse(input), isNull, reason: input);
      }
    });

    test('displays as 01712-345678', () {
      expect(PhoneNumber.tryParse('01712345678')!.display, '01712-345678');
    });

    test('an unverified number is kept and shown as typed', () {
      final number = PhoneNumber.unverified('12');
      expect(number.isValid, isFalse);
      expect(number.display, '12');
    });
  });

  group('PasswordStrength (handoff formula)', () {
    test('empty, short, then 1 + letter&digit + long-or-symbol', () {
      expect(PasswordStrength.of(''), PasswordStrength.none);
      expect(PasswordStrength.of('abc'), PasswordStrength.weak);
      expect(PasswordStrength.of('abcdef'), PasswordStrength.weak);
      expect(PasswordStrength.of('paddy2024'), PasswordStrength.good);
      expect(PasswordStrength.of('abcdefghij'), PasswordStrength.good);
      expect(PasswordStrength.of('paddy2024!'), PasswordStrength.strong);
    });
  });

  group('AuthFormValidator', () {
    test('sign up reports every failing field at once, in screen order', () {
      final failing = AuthFormValidator.signUp(
        name: 'R',
        phone: '123',
        division: null,
        password: '12345',
        acceptedTerms: false,
      );
      expect(failing, AuthField.values.toSet());
      expect(AuthFormValidator.firstOf(failing), AuthField.name);
    });

    test('a complete sign-up form passes', () {
      expect(
        AuthFormValidator.signUp(
          name: 'Rahima Begum',
          phone: '01712345678',
          division: Division.rajshahi,
          password: 'paddy2024',
          acceptedTerms: true,
        ),
        isEmpty,
      );
    });

    test('sign in checks only the number and password length', () {
      expect(AuthFormValidator.signIn(phone: '01712345678', password: 'secret'), isEmpty);
      expect(AuthFormValidator.signIn(phone: '12', password: ''), {AuthField.phone, AuthField.password});
    });
  });
}
