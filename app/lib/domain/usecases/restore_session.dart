import '../entities/session.dart';
import '../repositories/auth_repository.dart';

/// Decides where the splash goes: Home for a stored user, otherwise Sign in.
class RestoreSession {
  const RestoreSession(this._repository);

  final AuthRepository _repository;

  Future<Session> call() async {
    final user = await _repository.restoreSignedInUser();
    return user == null ? const SignedOut() : SignedIn(user);
  }
}
