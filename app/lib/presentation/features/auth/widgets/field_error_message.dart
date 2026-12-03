import '../../../../domain/validation/auth_form_validator.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/auth_form_state.dart';

/// The message under a field for its current error, or null.
extension FieldErrorMessage on AppLocalizations {
  String? fieldError(AuthField field, FieldError? error) => switch (error) {
    null => null,
    FieldError.wrongCredentials => errorWrongCredentials,
    FieldError.phoneTaken => errorPhoneTaken,
    FieldError.invalid => switch (field) {
      AuthField.name => errorName,
      AuthField.phone => errorPhone,
      AuthField.division => errorDivision,
      AuthField.password => errorPassword,
      AuthField.terms => errorTerms,
    },
  };
}
