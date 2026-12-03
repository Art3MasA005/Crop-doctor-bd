import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_language.dart';
import '../../navigation/app_navigator.dart';
import '../../providers/session_controller.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../../widgets/line_icon.dart';
import 'widgets/profile_avatar.dart';
import 'widgets/profile_scaffold.dart';

/// Profile for a guest: person avatar, "Guest", why to sign in, then
/// "Sign in" and "Create an account".
class GuestProfile extends ConsumerWidget {
  const GuestProfile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.appLanguage;

    // Leaving the guest session for the auth screens, as sign-out does.
    Future<void> leave(void Function(BuildContext) go) async {
      await ref.read(sessionProvider.notifier).signOut();
      if (context.mounted) go(context);
    }

    return ProfileScaffold(
      onBack: () => Navigator.of(context).pop(),
      items: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Column(
            children: [
              const Padding(padding: EdgeInsets.only(bottom: 8), child: ProfileAvatar(user: null)),
              const SizedBox(height: 8),
              Semantics(header: true, child: Text(l10n.profileGuestName, style: AppType.profileName)),
              const SizedBox(height: 8),
              Text(l10n.profileGuestMeta, style: AppType.profileMeta(lang), textAlign: TextAlign.center),
            ],
          ),
        ),
        Text(l10n.profileGuestBody, style: AppType.bodySoft(lang)),
        AppButton(
          label: l10n.signIn,
          icon: const ButtonIcon(LineGlyph.arrowRight, size: 22, strokeWidth: 2.2, after: true),
          onPressed: () => leave(AppNavigator.leaveApp),
        ),
        AppButton(
          label: l10n.createAnAccount,
          style: AppButtonStyle.outline,
          onPressed: () => leave(AppNavigator.leaveAppToSignUp),
        ),
      ],
    );
  }
}
