import 'dart:convert';

import 'package:crop_disease_detector/data/datasources/account_store.dart';
import 'package:crop_disease_detector/data/repositories/local_auth_repository.dart';
import 'package:crop_disease_detector/data/security/password_hasher.dart';
import 'package:crop_disease_detector/domain/entities/division.dart';
import 'package:crop_disease_detector/domain/repositories/auth_repository.dart';
import 'package:crop_disease_detector/domain/validation/phone_number.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

String hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

void main() {
  test('PBKDF2-HMAC-SHA256 matches the published test vector', () {
    // RFC 7914 section 11: P="passwd", S="salt", c=1, dkLen=64 (first 32 bytes).
    expect(
      hex(pbkdf2(utf8.encode('passwd'), utf8.encode('salt'), 1, 32)),
      '55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc',
    );
  });

  group('LocalAuthRepository', () {
    late LocalAuthRepository repository;
    late SharedPreferences prefs;
    final phone = PhoneNumber.tryParse('01712345678')!;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      // Few iterations: the test checks behaviour, not hashing cost.
      repository = LocalAuthRepository(AccountStore(prefs), const PasswordHasher(iterations: 10));
    });

    test('sign up stores a hash, never the password, and stays signed in', () async {
      final result = await repository.signUp(
        name: 'Rahima Begum',
        phone: phone,
        division: Division.rajshahi,
        password: 'paddy2024',
      );
      expect(result, isA<AuthSuccess>());
      expect(prefs.getString('accounts.v1'), isNot(contains('paddy2024')));
      expect((await repository.restoreSignedInUser())?.name, 'Rahima Begum');
    });

    test('sign in checks the password; the same number cannot sign up twice', () async {
      await repository.signUp(name: 'Rahima', phone: phone, division: Division.dhaka, password: 'paddy2024');
      await repository.signOut();
      expect(await repository.restoreSignedInUser(), isNull);

      expect(await repository.signIn(phone: phone, password: 'nope-nope'), isA<AuthFailure>());
      expect(await repository.signIn(phone: phone, password: 'paddy2024'), isA<AuthSuccess>());
      final again = await repository.signUp(name: 'X', phone: phone, division: Division.dhaka, password: 'another1');
      expect((again as AuthFailure).reason, AuthFailureReason.phoneAlreadyRegistered);
    });

    test('sign in without a password keeps the number across restarts', () async {
      final user = await repository.signInWithoutPassword(PhoneNumber.unverified('12'));
      expect(user.name, isEmpty);
      expect((await repository.restoreSignedInUser())?.phone.display, '12');
    });

    group('profile', () {
      final newPhone = PhoneNumber.tryParse('01811223344')!;

      setUp(() => repository.signUp(name: 'Rahima', phone: phone, division: Division.dhaka, password: 'paddy2024'));

      test('a new number moves the account: one record, still signed in, same password', () async {
        final result = await repository.updateProfile(
          current: phone,
          name: 'Rahima Begum',
          phone: newPhone,
          division: Division.rangpur,
        );
        final user = (result as AuthSuccess).user;
        expect((user.name, user.phone, user.division), ('Rahima Begum', newPhone, Division.rangpur));

        final accounts = jsonDecode(prefs.getString('accounts.v1')!) as Map<String, Object?>;
        expect(accounts.keys, ['1811223344'], reason: 'the old number must not keep a copy');
        expect((await repository.restoreSignedInUser())?.phone, newPhone);

        await repository.signOut();
        expect(await repository.signIn(phone: phone, password: 'paddy2024'), isA<AuthFailure>());
        expect(await repository.signIn(phone: newPhone, password: 'paddy2024'), isA<AuthSuccess>());
      });

      test("another account's number is refused and nothing changes", () async {
        await repository.signUp(name: 'Karim', phone: newPhone, division: Division.sylhet, password: 'jute2024');
        final result = await repository.updateProfile(
          current: phone,
          name: 'Changed',
          phone: newPhone,
          division: Division.dhaka,
        );
        expect((result as AuthFailure).reason, AuthFailureReason.phoneAlreadyRegistered);
        expect(await repository.signIn(phone: newPhone, password: 'jute2024'), isA<AuthSuccess>());
        expect((await repository.signIn(phone: phone, password: 'paddy2024') as AuthSuccess).user.name, 'Rahima');
      });

      test('the photo path is stored with the account and can be removed', () async {
        expect((await repository.setPhoto(phone, '/p/a.jpg')).photoPath, '/p/a.jpg');
        expect((await repository.restoreSignedInUser())?.photoPath, '/p/a.jpg');
        expect((await repository.setPhoto(phone, null)).photoPath, isNull);
        expect((await repository.restoreSignedInUser())?.photoPath, isNull);
      });

      test('delete removes the account and signs out', () async {
        await repository.deleteAccount(phone);
        expect(await repository.restoreSignedInUser(), isNull);
        expect(await repository.signIn(phone: phone, password: 'paddy2024'), isA<AuthFailure>());
        final again = await repository.signUp(name: 'R', phone: phone, division: Division.dhaka, password: 'paddy2024');
        expect(again, isA<AuthSuccess>(), reason: 'the number is free again');
      });

      test('someone signed in by number only has no account to change', () async {
        final other = PhoneNumber.tryParse('01911000000')!;
        final user = await repository.signInWithoutPassword(other);
        expect(user.hasAccount, isFalse);
        expect(
          () => repository.updateProfile(current: other, name: 'X Y', phone: other, division: Division.dhaka),
          throwsStateError,
        );
      });
    });
  });
}
