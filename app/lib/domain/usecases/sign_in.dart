import '../repositories/auth_repository.dart';
import '../validation/auth_form_validator.dart';
import '../validation/phone_number.dart';
import 'account_submission.dart';

/// Whether sign-in checks anything.
enum SignInPolicy {
  /// Valid Bangladeshi number, 6+ character password, matching account.
  verifyCredentials,

  /// Any number and any password sign in. The owner asked for this while
  /// accounts have no backend (2 Dec 2026); switch back in main.dart.
  acceptAny,
}

/// Signs the user in according to [policy].
class SignIn {
  const SignIn(this._repository, {this.policy = SignInPolicy.verifyCredentials});

  final AuthRepository _repository;
  final SignInPolicy policy;

  /// Field rules to check before submitting; none when sign-in is open.
  Set<AuthField> invalidFields({required String phone, required String password}) =>
      policy == SignInPolicy.acceptAny ? const {} : AuthFormValidator.signIn(phone: phone, password: password);

  Future<AccountSubmission> call({required String phone, required String password}) async {
    if (policy == SignInPolicy.acceptAny) {
      final number = PhoneNumber.tryParse(phone) ?? PhoneNumber.unverified(phone);
      return SubmissionAccepted(await _repository.signInWithoutPassword(number));
    }

    final invalid = invalidFields(phone: phone, password: password);
    if (invalid.isNotEmpty) return SubmissionInvalid(invalid);

    final result = await _repository.signIn(phone: PhoneNumber.tryParse(phone)!, password: password);
    return submissionFrom(result);
  }
}
