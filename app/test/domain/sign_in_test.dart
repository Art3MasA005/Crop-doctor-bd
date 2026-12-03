import 'package:crop_disease_detector/domain/usecases/account_submission.dart';
import 'package:crop_disease_detector/domain/usecases/sign_in.dart';
import 'package:crop_disease_detector/domain/validation/auth_form_validator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

void main() {
  group('SignIn with verifyCredentials', () {
    final signIn = SignIn(FakeAuthRepository());

    test('an invalid form never reaches the repository', () async {
      final result = await signIn(phone: '12', password: '');
      expect(result, isA<SubmissionInvalid>());
      expect((result as SubmissionInvalid).fields, {AuthField.phone, AuthField.password});
    });

    test('a wrong password is rejected', () async {
      expect(await signIn(phone: '01712345678', password: 'wrong-one'), isA<SubmissionRejected>());
    });

    test('the right password signs in', () async {
      final result = await signIn(phone: '01712345678', password: 'secret1');
      expect((result as SubmissionAccepted).user.name, 'Rahima Begum');
    });
  });

  group('SignIn with acceptAny (verification switched off)', () {
    final signIn = SignIn(FakeAuthRepository(), policy: SignInPolicy.acceptAny);

    test('reports no field errors at all', () {
      expect(signIn.invalidFields(phone: '', password: ''), isEmpty);
    });

    test('any number and any password sign in', () async {
      for (final (phone, password) in [('12', ''), ('', 'x'), ('01712345678', 'wrong-one')]) {
        expect(
          await signIn(phone: phone, password: password),
          isA<SubmissionAccepted>(),
          reason: '$phone/$password',
        );
      }
    });

    test('a known number still opens its own account', () async {
      final result = await signIn(phone: '01712345678', password: 'anything');
      expect((result as SubmissionAccepted).user.name, 'Rahima Begum');
    });
  });
}
