import 'package:flutter/foundation.dart';

import '../../../../domain/entities/app_user.dart';
import '../../../../domain/validation/auth_form_validator.dart';

/// Why a field is marked red.
enum FieldError {
  /// The field's own rule failed (e.g. "Use at least 6 characters").
  invalid,

  /// Sign in: no account matched the number and password.
  wrongCredentials,

  /// Sign up: the number already has an account.
  phoneTaken,
}

@immutable
class AuthFormState {
  const AuthFormState({
    this.errors = const {},
    this.submitting = false,
    this.shakes = 0,
    this.focusRequest,
    this.createdUser,
  });

  final Map<AuthField, FieldError> errors;
  final bool submitting;

  /// Increments on every failed submit; the form shakes when it changes.
  final int shakes;

  /// The field to focus after a failed submit, with a serial so the same
  /// field can be requested twice in a row.
  final (AuthField, int)? focusRequest;

  /// Sign up only: set while the "Account created" overlay plays.
  final AppUser? createdUser;

  AuthFormState copyWith({
    Map<AuthField, FieldError>? errors,
    bool? submitting,
    int? shakes,
    (AuthField, int)? focusRequest,
    AppUser? createdUser,
  }) => AuthFormState(
    errors: errors ?? this.errors,
    submitting: submitting ?? this.submitting,
    shakes: shakes ?? this.shakes,
    focusRequest: focusRequest ?? this.focusRequest,
    createdUser: createdUser ?? this.createdUser,
  );

  /// Shows [errors], shakes the form and focuses the first failing field.
  AuthFormState rejected(Map<AuthField, FieldError> errors) => AuthFormState(
    errors: errors,
    shakes: shakes + 1,
    focusRequest: (AuthFormValidator.firstOf(errors.keys.toSet())!, shakes + 1),
  );

  /// Typing in a field clears that field's error.
  AuthFormState cleared(AuthField field) {
    if (!errors.containsKey(field)) return this;
    return copyWith(errors: Map.of(errors)..remove(field));
  }
}
