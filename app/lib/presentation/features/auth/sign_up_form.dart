import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/entities/division.dart';
import '../../../domain/validation/auth_form_validator.dart';
import '../../../domain/validation/password_strength.dart';
import '../../l10n/app_language.dart';
import '../../widgets/app_button.dart';
import 'state/auth_form_state.dart';
import 'widgets/auth_form_field.dart';
import 'widgets/auth_text_input.dart';
import 'widgets/division_input.dart';
import 'widgets/eye_toggle.dart';
import 'widgets/field_error_message.dart';
import 'widgets/password_meter.dart';
import 'widgets/phone_prefix.dart';
import 'widgets/terms_checkbox.dart';

/// Controllers and focus nodes for the sign-up form, owned by the screen.
class SignUpFields {
  final name = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final focus = {for (final f in AuthField.values) f: FocusNode()};

  void dispose() {
    name.dispose();
    phone.dispose();
    password.dispose();
    for (final node in focus.values) {
      node.dispose();
    }
  }
}

/// Full name, mobile number, division, password with strength meter, terms,
/// and the Create account button. 18 between fields, button pushed down 4.
class SignUpForm extends StatelessWidget {
  const SignUpForm({
    super.key,
    required this.state,
    required this.fields,
    required this.division,
    required this.acceptedTerms,
    required this.passwordVisible,
    required this.onDivision,
    required this.onTerms,
    required this.onTogglePassword,
    required this.onEdited,
    required this.onSubmit,
  });

  final AuthFormState state;
  final SignUpFields fields;
  final Division? division;
  final bool acceptedTerms;
  final bool passwordVisible;
  final ValueChanged<Division> onDivision;
  final ValueChanged<bool> onTerms;
  final VoidCallback onTogglePassword;
  final ValueChanged<AuthField> onEdited;
  final VoidCallback onSubmit;

  static const fieldGap = 18.0;
  static const buttonPushDown = 4.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String? error(AuthField f) => l10n.fieldError(f, state.errors[f]);
    bool bad(AuthField f) => state.errors.containsKey(f);

    final children = <Widget>[
      AuthFormField(
        label: l10n.fieldFullName,
        error: error(AuthField.name),
        control: AuthTextInput(
          controller: fields.name,
          focusNode: fields.focus[AuthField.name]!,
          hint: l10n.namePlaceholder,
          hasError: bad(AuthField.name),
          onChanged: (_) => onEdited(AuthField.name),
          autofillHints: const [AutofillHints.name],
          capitalization: TextCapitalization.words,
        ),
      ),
      AuthFormField(
        label: l10n.fieldMobileNumber,
        error: error(AuthField.phone),
        control: AuthTextInput(
          controller: fields.phone,
          focusNode: fields.focus[AuthField.phone]!,
          hint: l10n.phonePlaceholder,
          hasError: bad(AuthField.phone),
          onChanged: (_) => onEdited(AuthField.phone),
          leading: const PhonePrefix(),
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(11)],
          autofillHints: const [AutofillHints.telephoneNumberNational],
        ),
      ),
      AuthFormField(
        label: l10n.fieldDivision,
        error: error(AuthField.division),
        control: DivisionInput(
          value: division,
          focusNode: fields.focus[AuthField.division]!,
          hasError: bad(AuthField.division),
          onChanged: onDivision,
        ),
      ),
      AuthFormField(
        label: l10n.fieldPassword,
        error: error(AuthField.password),
        extra: ValueListenableBuilder<TextEditingValue>(
          valueListenable: fields.password,
          builder: (context, value, _) => PasswordMeter(strength: PasswordStrength.of(value.text)),
        ),
        control: AuthTextInput(
          controller: fields.password,
          focusNode: fields.focus[AuthField.password]!,
          hint: l10n.passwordPlaceholder,
          hasError: bad(AuthField.password),
          onChanged: (_) => onEdited(AuthField.password),
          obscure: !passwordVisible,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          trailing: EyeToggle(visible: passwordVisible, onToggle: onTogglePassword),
        ),
      ),
      Focus(
        focusNode: fields.focus[AuthField.terms],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TermsCheckbox(checked: acceptedTerms, onChanged: onTerms),
            if (error(AuthField.terms) != null) ...[
              const SizedBox(height: AuthFormField.gap),
              FieldErrorText(message: error(AuthField.terms)!),
            ],
          ],
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: fieldGap), children[i]],
        const SizedBox(height: fieldGap + buttonPushDown),
        AppButton(
          label: l10n.createAccount,
          style: AppButtonStyle.authPrimary,
          loading: state.submitting,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}
