import '../entities/division.dart';
import 'phone_number.dart';

/// Fields on the sign-in, sign-up and profile forms, in on-screen order. The
/// order matters: after a failed submit the first failing field gets focus.
enum AuthField { name, phone, division, password, terms }

/// Validation rules shared by every account form.
///
/// Submitting shows every failing field at once rather than stopping at the
/// first, so the farmer sees everything to fix in one go.
abstract final class AuthFormValidator {
  static const minNameLength = 2;
  static const minPasswordLength = 6;

  static Set<AuthField> signIn({required String phone, required String password}) => {
    if (PhoneNumber.tryParse(phone) == null) AuthField.phone,
    if (password.length < minPasswordLength) AuthField.password,
  };

  static Set<AuthField> signUp({
    required String name,
    required String phone,
    required Division? division,
    required String password,
    required bool acceptedTerms,
  }) => {
    if (name.trim().length < minNameLength) AuthField.name,
    if (PhoneNumber.tryParse(phone) == null) AuthField.phone,
    if (division == null) AuthField.division,
    if (password.length < minPasswordLength) AuthField.password,
    if (!acceptedTerms) AuthField.terms,
  };

  /// Profile's "Personal details": the sign-up rules for the fields it has.
  static Set<AuthField> profile({required String name, required String phone, required Division? division}) => {
    if (name.trim().length < minNameLength) AuthField.name,
    if (PhoneNumber.tryParse(phone) == null) AuthField.phone,
    if (division == null) AuthField.division,
  };

  /// The field that should receive focus after a failed submit.
  static AuthField? firstOf(Set<AuthField> failing) {
    for (final field in AuthField.values) {
      if (failing.contains(field)) return field;
    }
    return null;
  }
}
