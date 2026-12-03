import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validation/auth_form_validator.dart';

/// What happened when an account form was submitted.
sealed class AccountSubmission {
  const AccountSubmission();
}

/// Local validation failed; nothing was sent anywhere.
final class SubmissionInvalid extends AccountSubmission {
  const SubmissionInvalid(this.fields);
  final Set<AuthField> fields;
}

/// The form was valid but the account store said no.
final class SubmissionRejected extends AccountSubmission {
  const SubmissionRejected(this.reason);
  final AuthFailureReason reason;
}

final class SubmissionAccepted extends AccountSubmission {
  const SubmissionAccepted(this.user);
  final AppUser user;
}

AccountSubmission submissionFrom(AuthResult result) => switch (result) {
  AuthSuccess(:final user) => SubmissionAccepted(user),
  AuthFailure(:final reason) => SubmissionRejected(reason),
};
