import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../domain/entities/division.dart';
import '../../../../domain/validation/auth_form_validator.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/surface.dart';
import '../../auth/state/auth_form_state.dart';
import '../../auth/widgets/auth_form_field.dart';
import '../../auth/widgets/auth_input_box.dart';
import '../../auth/widgets/auth_text_input.dart';
import '../../auth/widgets/division_input.dart';
import '../../auth/widgets/field_error_message.dart';
import '../../auth/widgets/phone_prefix.dart';

/// Controllers and focus nodes for "Personal details", owned by the screen.
class ProfileFields {
  ProfileFields({required String name, required String phone})
    : name = TextEditingController(text: name),
      phone = TextEditingController(text: phone);

  final TextEditingController name;
  final TextEditingController phone;
  final focus = {
    for (final f in [AuthField.name, AuthField.phone, AuthField.division]) f: FocusNode(),
  };

  void dispose() {
    name.dispose();
    phone.dispose();
    for (final node in focus.values) {
      node.dispose();
    }
  }
}

/// `.form`: glass card, radius 32, padding 20, gap 16. Title, Full name,
/// Mobile number, Division, "Save changes".
///
/// [onSave] null means there is no account to save to: the fields are shown
/// read-only and a line above the disabled button says why.
class PersonalDetailsCard extends StatelessWidget {
  const PersonalDetailsCard({
    super.key,
    required this.state,
    required this.fields,
    required this.division,
    required this.onDivision,
    required this.onEdited,
    required this.onSave,
  });

  final AuthFormState state;
  final ProfileFields fields;
  final Division? division;
  final ValueChanged<Division> onDivision;
  final ValueChanged<AuthField> onEdited;
  final VoidCallback? onSave;

  static const _gap = 16.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final editable = onSave != null;
    String? error(AuthField f) => l10n.fieldError(f, state.errors[f]);
    bool bad(AuthField f) => state.errors.containsKey(f);

    final children = <Widget>[
      Semantics(header: true, child: Text(l10n.personalDetails, style: AppType.formTitle(lang))),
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
          style: InputBoxStyle.app,
          readOnly: !editable,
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
          textInputAction: TextInputAction.done,
          style: InputBoxStyle.app,
          readOnly: !editable,
        ),
      ),
      AuthFormField(
        label: l10n.fieldDivision,
        error: error(AuthField.division),
        control: DivisionInput(
          value: division,
          focusNode: fields.focus[AuthField.division]!,
          hasError: bad(AuthField.division),
          onChanged: editable ? onDivision : null,
          style: InputBoxStyle.app,
        ),
      ),
      if (!editable) Text(l10n.profileNeedsAccount, style: AppType.footnote(lang)),
      AppButton(label: l10n.saveChanges, loading: state.submitting, onPressed: onSave),
    ];

    return Surface(
      recipe: AppSurfaces.glass,
      borderRadius: BorderRadius.circular(AppRadius.form),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: _gap), children[i]],
        ],
      ),
    );
  }
}
