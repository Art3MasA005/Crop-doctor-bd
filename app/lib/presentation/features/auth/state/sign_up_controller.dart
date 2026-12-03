import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/app_user.dart';
import '../../../../domain/entities/division.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../../domain/usecases/account_submission.dart';
import '../../../../domain/validation/auth_form_validator.dart';
import '../../../providers/dependencies.dart';
import '../../../providers/session_controller.dart';
import '../../../theme/app_motion.dart';
import 'auth_form_state.dart';

class SignUpController extends AutoDisposeNotifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  void clear(AuthField field) => state = state.cleared(field);

  /// On success the "Account created" overlay plays (state.createdUser is
  /// set); the screen then calls [finish] to enter the app.
  Future<void> submit({
    required String name,
    required String phone,
    required Division? division,
    required String password,
    required bool acceptedTerms,
  }) async {
    if (state.submitting) return;
    final invalid = AuthFormValidator.signUp(
      name: name,
      phone: phone,
      division: division,
      password: password,
      acceptedTerms: acceptedTerms,
    );
    if (invalid.isNotEmpty) {
      state = state.rejected({for (final f in invalid) f: FieldError.invalid});
      return;
    }

    state = state.copyWith(submitting: true, errors: const {});
    final (result, _) = await (
      ref.read(signUpProvider)(
        name: name,
        phone: phone,
        division: division,
        password: password,
        acceptedTerms: acceptedTerms,
      ),
      Future<void>.delayed(AppDurations.submitFake),
    ).wait;

    state = switch (result) {
      SubmissionAccepted(:final user) => state.copyWith(submitting: false, createdUser: user),
      SubmissionRejected(:final reason) => state.rejected(switch (reason) {
        AuthFailureReason.phoneAlreadyRegistered => {AuthField.phone: FieldError.phoneTaken},
        AuthFailureReason.wrongCredentials => {AuthField.password: FieldError.wrongCredentials},
      }),
      SubmissionInvalid(:final fields) => state.rejected({for (final f in fields) f: FieldError.invalid}),
    };
  }

  /// Ends the success overlay: the new user is now the session.
  AppUser? finish() {
    final user = state.createdUser;
    if (user != null) ref.read(sessionProvider.notifier).signedIn(user);
    return user;
  }
}

final signUpControllerProvider = AutoDisposeNotifierProvider<SignUpController, AuthFormState>(SignUpController.new);
