import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/app_user.dart';
import '../../../../domain/usecases/account_submission.dart';
import '../../../../domain/validation/auth_form_validator.dart' show AuthField;
import '../../../providers/dependencies.dart';
import '../../../providers/session_controller.dart';
import '../../../theme/app_motion.dart';
import 'auth_form_state.dart';

class SignInController extends AutoDisposeNotifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  void clear(AuthField field) => state = state.cleared(field);

  /// Returns the signed-in user, or null if the form was rejected.
  ///
  /// Local rules are checked first so a mistake shakes the form at once;
  /// only a valid form shows the loading dots, for at least 1000 ms as in
  /// the design (the real call runs during that time).
  Future<AppUser?> submit({required String phone, required String password}) async {
    if (state.submitting) return null;
    final invalid = ref.read(signInProvider).invalidFields(phone: phone, password: password);
    if (invalid.isNotEmpty) {
      state = state.rejected({for (final f in invalid) f: FieldError.invalid});
      return null;
    }

    state = state.copyWith(submitting: true, errors: const {});
    final (result, _) = await (
      ref.read(signInProvider)(phone: phone, password: password),
      Future<void>.delayed(AppDurations.submitFake),
    ).wait;

    switch (result) {
      case SubmissionAccepted(:final user):
        ref.read(sessionProvider.notifier).signedIn(user);
        state = state.copyWith(submitting: false);
        return user;
      case SubmissionRejected():
        // One message for unknown number and wrong password alike, so the
        // form never reveals which numbers have accounts.
        state = state.rejected({AuthField.password: FieldError.wrongCredentials});
      case SubmissionInvalid(:final fields):
        state = state.rejected({for (final f in fields) f: FieldError.invalid});
    }
    return null;
  }
}

final signInControllerProvider = AutoDisposeNotifierProvider<SignInController, AuthFormState>(SignInController.new);
