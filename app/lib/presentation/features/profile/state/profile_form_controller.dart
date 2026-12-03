import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/app_user.dart';
import '../../../../domain/entities/division.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../../domain/usecases/account_submission.dart';
import '../../../../domain/validation/auth_form_validator.dart';
import '../../../providers/dependencies.dart';
import '../../../providers/session_controller.dart';
import '../../auth/state/auth_form_state.dart';

/// "Personal details" on Profile: the sign-up rules, and on success the
/// header and Home's greeting update in place.
class ProfileFormController extends AutoDisposeNotifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  void clear(AuthField field) => state = state.cleared(field);

  /// Returns the saved user, or null if the form was rejected.
  Future<AppUser?> submit({
    required AppUser user,
    required String name,
    required String phone,
    required Division? division,
  }) async {
    if (state.submitting) return null;
    state = state.copyWith(submitting: true, errors: const {});
    final result = await ref.read(updateProfileProvider)(user: user, name: name, phone: phone, division: division);
    switch (result) {
      case SubmissionAccepted(:final user):
        state = const AuthFormState();
        ref.read(sessionProvider.notifier).userUpdated(user);
        return user;
      case SubmissionInvalid(:final fields):
        state = state.rejected({for (final f in fields) f: FieldError.invalid});
      case SubmissionRejected(:final reason):
        state = state.rejected(switch (reason) {
          AuthFailureReason.phoneAlreadyRegistered => {AuthField.phone: FieldError.phoneTaken},
          AuthFailureReason.wrongCredentials => {AuthField.phone: FieldError.wrongCredentials},
        });
    }
    return null;
  }
}

final profileFormControllerProvider = AutoDisposeNotifierProvider<ProfileFormController, AuthFormState>(
  ProfileFormController.new,
);
