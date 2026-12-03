import 'package:flutter/widgets.dart';

import '../../../../domain/entities/app_user.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/avatar.dart';
import '../../../widgets/icon_circle.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/stat_card.dart';

/// Settings' first card. Signed in: avatar 50, name and number, "Edit
/// profile". Guest ([user] null): "No account", why to sign in, "Sign in".
class SettingsAccountCard extends StatelessWidget {
  const SettingsAccountCard({super.key, required this.user, required this.onEditProfile, required this.onSignIn});

  final AppUser? user;
  final VoidCallback onEditProfile;
  final VoidCallback onSignIn;

  static const _avatar = 50.0;
  static const _gap = 14.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final user = this.user;

    if (user == null) {
      return StatCard(
        children: [
          Row(
            children: [
              const IconCircle(LineGlyph.person),
              const SizedBox(width: _gap),
              Expanded(child: Text(l10n.settingsNoAccount, style: AppType.value(lang))),
            ],
          ),
          Text(l10n.settingsNoAccountBody, style: AppType.label(lang)),
          AppButton(label: l10n.signIn, onPressed: onSignIn),
        ],
      );
    }

    final name = user.name.trim();
    return StatCard(
      children: [
        Row(
          children: [
            Avatar(user: user, size: _avatar),
            const SizedBox(width: _gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name.isEmpty ? l10n.settingsSignedIn : name, style: AppType.value(lang)),
                  Text(user.phone.display, style: AppType.label(lang), strutStyle: AppType.inlineLabelStrut),
                ],
              ),
            ),
          ],
        ),
        AppButton(label: l10n.editProfile, style: AppButtonStyle.outline, onPressed: onEditProfile),
      ],
    );
  }
}
