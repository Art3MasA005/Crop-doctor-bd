import 'app_user.dart';

/// Who is using the app right now.
///
/// A guest session is never persisted: on the next launch the splash goes to
/// Sign in, exactly as the design's flow table says ("Sign in, or Home if a
/// user is stored").
sealed class Session {
  const Session();
}

final class SignedOut extends Session {
  const SignedOut();
}

final class GuestSession extends Session {
  const GuestSession();
}

final class SignedIn extends Session {
  const SignedIn(this.user);
  final AppUser user;
}
