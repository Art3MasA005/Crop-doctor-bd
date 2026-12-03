import '../entities/app_user.dart';
import '../entities/division.dart';
import '../repositories/auth_repository.dart';
import '../validation/auth_form_validator.dart';
import '../validation/phone_number.dart';
import 'account_submission.dart';

/// Validates Profile's "Personal details" and, if they pass, saves them.
class UpdateProfile {
  const UpdateProfile(this._repository);

  final AuthRepository _repository;

  Future<AccountSubmission> call({
    required AppUser user,
    required String name,
    required String phone,
    required Division? division,
  }) async {
    // The screen disables Save for these users; reaching here is a bug.
    if (!user.hasAccount) throw StateError('No stored account to update');
    final invalid = AuthFormValidator.profile(name: name, phone: phone, division: division);
    if (invalid.isNotEmpty) return SubmissionInvalid(invalid);

    final result = await _repository.updateProfile(
      current: user.phone,
      name: name.trim(),
      phone: PhoneNumber.tryParse(phone)!,
      division: division!,
    );
    return submissionFrom(result);
  }
}
