import 'package:flutter/widgets.dart';

import '../../../../domain/entities/app_user.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_typography.dart';
import 'photo_actions.dart';
import 'profile_avatar.dart';

/// `.phero`: avatar, name, "phone · division", and the photo pills. Centred,
/// gap 8, padding 8 0 4.
///
/// For someone without an account there is nowhere to keep a photo, so the
/// badge and pills are left out rather than shown and refused.
class ProfileIdentity extends StatelessWidget {
  const ProfileIdentity({super.key, required this.user, required this.onPickPhoto, required this.onRemovePhoto});

  final AppUser user;
  final VoidCallback onPickPhoto;
  final VoidCallback onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final division = user.division;
    final meta = division == null ? user.phone.display : '${user.phone.display} · ${l10n.division(division)}';
    final pickLabel = user.photoPath == null ? l10n.addPhoto : l10n.changePhoto;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ProfileAvatar(user: user, onPickPhoto: user.hasAccount ? onPickPhoto : null, pickLabel: pickLabel),
          ),
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              user.name.trim().isEmpty ? l10n.profileNoName : user.name,
              style: AppType.profileName,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          Text(meta, style: AppType.profileMeta(lang), textAlign: TextAlign.center),
          if (user.hasAccount) ...[
            const SizedBox(height: 8 + 6),
            PhotoActions(hasPhoto: user.photoPath != null, onPick: onPickPhoto, onRemove: onRemovePhoto),
          ],
        ],
      ),
    );
  }
}
