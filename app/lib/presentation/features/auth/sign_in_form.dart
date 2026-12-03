import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/validation/auth_form_validator.dart';
import '../../l10n/app_language.dart';
import '../../widgets/app_button.dart';
import '../../widgets/underlined_link.dart';
import 'state/auth_form_state.dart';
import 'widgets/auth_form_field.dart';
import 'widgets/auth_text_input.dart';
import 'widgets/eye_toggle.dart';
import 'widgets/field_error_message.dart';
import 'widgets/phone_prefix.dart';

/// Mobile number, password, "Forgot password?" and the Sign in button.
///
/// Gaps from the prototype: 18 between fields, the link row pulled up 8
/// (`.auth .rowlink`), the button pushed down 4 (`.auth .btn.dark`).
class SignInForm extends StatelessWidget {
  const SignInForm({
    super.key,
    required this.state,
    required this.phone,
    required this.password,
    required this.phoneFocus,
    required this.passwordFocus,
    required this.passwordVisible,
    required this.onTogglePassword,
    required this.onEdited,
    required this.onForgot,
    required this.onSubmit,
  });

  final AuthFormState state;
  final TextEditingController phone;
  final TextEditingController password;
  final FocusNode phoneFocus;
  final FocusNode passwordFocus;
  final bool passwordVisible;
  final VoidCallback onTogglePassword;
  final ValueChanged<AuthField> onEdited;
  final VoidCallback onForgot;
  final VoidCallback onSubmit;

  static const fieldGap = 18.0;
  static const linkPullUp = 8.0;
  static const buttonPushDown = 4.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthFormField(
          label: l10n.fieldMobileNumber,
          error: l10n.fieldError(AuthField.phone, state.errors[AuthField.phone]),
          control: AuthTextInput(
            controller: phone,
            focusNode: phoneFocus,
            hint: l10n.phonePlaceholder,
            hasError: state.errors.containsKey(AuthField.phone),
            onChanged: (_) => onEdited(AuthField.phone),
            leading: const PhonePrefix(),
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(11)],
            autofillHints: const [AutofillHints.telephoneNumberNational],
          ),
        ),
        const SizedBox(height: fieldGap),
        AuthFormField(
          label: l10n.fieldPassword,
          error: l10n.fieldError(AuthField.password, state.errors[AuthField.password]),
          control: AuthTextInput(
            controller: password,
            focusNode: passwordFocus,
            hint: l10n.passwordPlaceholder,
            hasError: state.errors.containsKey(AuthField.password),
            onChanged: (_) => onEdited(AuthField.password),
            obscure: !passwordVisible,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onSubmit(),
            trailing: EyeToggle(visible: passwordVisible, onToggle: onTogglePassword),
          ),
        ),
        const SizedBox(height: fieldGap - linkPullUp),
        Align(
          alignment: Alignment.centerRight,
          child: UnderlinedLink(label: l10n.forgotPassword, onTap: onForgot),
        ),
        const SizedBox(height: fieldGap + buttonPushDown),
        AppButton(
          label: l10n.signIn,
          style: AppButtonStyle.authPrimary,
          loading: state.submitting,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}
