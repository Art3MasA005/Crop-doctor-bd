import '../../domain/entities/app_user.dart';
import '../../domain/entities/division.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/validation/phone_number.dart';
import '../datasources/account_store.dart';
import '../security/password_hasher.dart';

/// Accounts kept only on this phone.
///
/// Stand-in until the owner decides on an account backend (design handoff,
/// "Accounts"). Everything above the data layer talks to [AuthRepository], so
/// a server-backed version replaces this class and nothing else.
class LocalAuthRepository implements AuthRepository {
  const LocalAuthRepository(this._store, this._hasher);

  final AccountStore _store;
  final PasswordHasher _hasher;

  @override
  Future<AppUser?> restoreSignedInUser() async {
    final phone = _store.signedInPhone;
    if (phone == null) return null;
    final account = _store.find(phone);
    // A number signed in without an account (open sign-in) has no record.
    if (account == null) return AppUser(name: '', phone: PhoneNumber.fromStorage(phone));
    return _toUser(account);
  }

  @override
  Future<AppUser> signInWithoutPassword(PhoneNumber phone) async {
    await _store.setSignedInPhone(phone.significant);
    final account = _store.find(phone.significant);
    return account == null ? AppUser(name: '', phone: phone) : _toUser(account);
  }

  @override
  Future<AuthResult> signIn({required PhoneNumber phone, required String password}) async {
    final account = _store.find(phone.significant);
    if (account == null || !await _hasher.verify(password, account.passwordRecord)) {
      return const AuthFailure(AuthFailureReason.wrongCredentials);
    }
    await _store.setSignedInPhone(account.phone);
    return AuthSuccess(_toUser(account));
  }

  @override
  Future<AuthResult> signUp({
    required String name,
    required PhoneNumber phone,
    required Division division,
    required String password,
  }) async {
    if (_store.find(phone.significant) != null) {
      return const AuthFailure(AuthFailureReason.phoneAlreadyRegistered);
    }
    final account = StoredAccount(
      name: name,
      phone: phone.significant,
      division: division.name,
      passwordRecord: await _hasher.hash(password),
    );
    await _store.save(account);
    await _store.setSignedInPhone(account.phone);
    return AuthSuccess(_toUser(account));
  }

  @override
  Future<void> signOut() => _store.setSignedInPhone(null);

  @override
  Future<AuthResult> updateProfile({
    required PhoneNumber current,
    required String name,
    required PhoneNumber phone,
    required Division division,
  }) async {
    final account = _existing(current);
    if (phone != current && _store.find(phone.significant) != null) {
      return const AuthFailure(AuthFailureReason.phoneAlreadyRegistered);
    }
    final updated = account.copyWith(name: name, phone: phone.significant, division: division.name);
    await _store.move(account.phone, updated);
    if (_store.signedInPhone == account.phone) await _store.setSignedInPhone(updated.phone);
    return AuthSuccess(_toUser(updated));
  }

  @override
  Future<AppUser> setPhoto(PhoneNumber phone, String? photoPath) async {
    final updated = _existing(phone).withPhoto(photoPath);
    await _store.save(updated);
    return _toUser(updated);
  }

  @override
  Future<void> deleteAccount(PhoneNumber phone) async {
    await _store.remove(_existing(phone).phone);
    await _store.setSignedInPhone(null);
  }

  /// Profile only offers these actions to someone with an account, so a
  /// missing one is a bug, not a user error.
  StoredAccount _existing(PhoneNumber phone) =>
      _store.find(phone.significant) ?? (throw StateError('No stored account for ${phone.significant}'));

  /// A stored division that no longer parses means corrupt data. Failing
  /// loudly beats silently showing the farmer the wrong division.
  static AppUser _toUser(StoredAccount account) {
    final division = Division.fromName(account.division);
    if (division == null) {
      throw FormatException('Unknown stored division', account.division);
    }
    return AppUser(
      name: account.name,
      phone: PhoneNumber.fromStorage(account.phone),
      division: division,
      photoPath: account.photoPath,
    );
  }
}
