import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/entities/session.dart';
import 'dependencies.dart';

/// Who is using the app. Starts by restoring a stored sign-in.
class SessionController extends AsyncNotifier<Session> {
  @override
  Future<Session> build() => ref.read(restoreSessionProvider)();

  void signedIn(AppUser user) => state = AsyncData(SignedIn(user));

  void continueAsGuest() => state = const AsyncData(GuestSession());

  /// Profile changed the signed-in user's details or photo.
  void userUpdated(AppUser user) => state = AsyncData(SignedIn(user));

  Future<void> deleteAccount(AppUser user) async {
    await ref.read(deleteAccountProvider)(user);
    state = const AsyncData(SignedOut());
  }

  Future<void> signOut() async {
    await ref.read(signOutProvider)();
    state = const AsyncData(SignedOut());
  }
}

final sessionProvider = AsyncNotifierProvider<SessionController, Session>(SessionController.new);

/// The signed-in user, or null for a guest or while restoring.
final currentUserProvider = Provider<AppUser?>((ref) {
  final session = ref.watch(sessionProvider).valueOrNull;
  return session is SignedIn ? session.user : null;
});
