import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/app_user.dart';
import '../../../domain/entities/session.dart';
import '../../navigation/app_navigator.dart';
import '../../providers/session_controller.dart';
import 'guest_profile.dart';
import 'signed_in_profile.dart';

/// Profile (depth 1, opened from Home's avatar).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  /// Sign out and Delete account end the session while this screen is
  /// still fading out; it keeps showing who was signed in rather than
  /// flashing the guest layout.
  AppUser? _shown;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).valueOrNull;
    switch (session) {
      case SignedIn(:final user):
        _shown = user;
      case GuestSession():
        _shown = null;
      case SignedOut() || null:
        break;
    }
    final user = _shown;
    if (user == null) return const GuestProfile();
    return SignedInProfile(
      user: user,
      onReliability: () => AppNavigator.openReliability(context),
      onSettings: () => AppNavigator.settingsFromProfile(context),
    );
  }
}
