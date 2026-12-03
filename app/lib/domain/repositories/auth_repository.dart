import '../entities/app_user.dart';
import '../entities/division.dart';
import '../validation/phone_number.dart';

/// Accounts and the signed-in user.
///
/// The UI is built only against this interface. Whether accounts live on the
/// phone or behind a server is an open product decision (design handoff,
/// "Accounts"), so swapping the backend means one new data-layer class.
abstract interface class AuthRepository {
  /// The user who stayed signed in last time, or null.
  Future<AppUser?> restoreSignedInUser();

  Future<AuthResult> signIn({required PhoneNumber phone, required String password});

  /// Signs in with only a number, no password check. Used while the owner
  /// has verification switched off (`SignInPolicy.acceptAny`). Returns the
  /// stored account for that number, or a nameless user if there is none.
  Future<AppUser> signInWithoutPassword(PhoneNumber phone);

  Future<AuthResult> signUp({
    required String name,
    required PhoneNumber phone,
    required Division division,
    required String password,
  });

  Future<void> signOut();

  /// Changes the signed-in account's details. A new [phone] moves the
  /// account to that number, and fails with
  /// [AuthFailureReason.phoneAlreadyRegistered] if another account has it.
  /// Throws [StateError] if [current] has no stored account.
  Future<AuthResult> updateProfile({
    required PhoneNumber current,
    required String name,
    required PhoneNumber phone,
    required Division division,
  });

  /// Points the account at a new photo file, or at none when [photoPath] is
  /// null. The caller owns the files themselves.
  Future<AppUser> setPhoto(PhoneNumber phone, String? photoPath);

  /// Removes the account (name, number, photo path) and signs out. Scans are
  /// not part of an account and stay on the phone.
  Future<void> deleteAccount(PhoneNumber phone);
}

/// Outcome of a sign-in or sign-up. Expected failures are values, not
/// exceptions, so the form can show them next to the right field.
sealed class AuthResult {
  const AuthResult();
}

final class AuthSuccess extends AuthResult {
  const AuthSuccess(this.user);
  final AppUser user;
}

final class AuthFailure extends AuthResult {
  const AuthFailure(this.reason);
  final AuthFailureReason reason;
}

enum AuthFailureReason {
  /// No account with this number, or the password does not match. One reason
  /// for both, so the form does not reveal which numbers have accounts.
  wrongCredentials,

  /// Sign up with a number that already has an account.
  phoneAlreadyRegistered,
}
