import '../entities/division.dart';
import '../repositories/auth_repository.dart';
import '../validation/auth_form_validator.dart';
import '../validation/phone_number.dart';
import 'account_submission.dart';

/// Validates the sign-up form and, if it passes, creates the account and
/// signs the new user in.
class SignUp {
  const SignUp(this._repository);

  final AuthRepository _repository;

  Future<AccountSubmission> call({
    required String name,
    required String phone,
    required Division? division,
    required String password,
    required bool acceptedTerms,
  }) async {
    final invalid = AuthFormValidator.signUp(
      name: name,
      phone: phone,
      division: division,
      password: password,
      acceptedTerms: acceptedTerms,
    );
    if (invalid.isNotEmpty) return SubmissionInvalid(invalid);

    final result = await _repository.signUp(
      name: name.trim(),
      phone: PhoneNumber.tryParse(phone)!,
      division: division!,
      password: password,
    );
    return submissionFrom(result);
  }
}
