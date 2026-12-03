import 'package:flutter/widgets.dart';

import '../../../../domain/entities/app_user.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/css.dart';
import '../../../widgets/avatar.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';

/// `.pav`: the 116 avatar, with the dark camera badge (`.camb`) at its
/// bottom right when [onPickPhoto] is given.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.user, this.onPickPhoto, this.pickLabel});

  final AppUser? user;
  final VoidCallback? onPickPhoto;
  final String? pickLabel;

  /// `.camb` sits at right/bottom -2 and has a 3 px white ring.
  static const _badgeOffset = -2.0;
  static const _badgeRing = 3.0;

  @override
  Widget build(BuildContext context) {
    final avatar = Avatar(user: user, size: AppSize.profileAvatar);
    if (onPickPhoto == null) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: _badgeOffset,
          bottom: _badgeOffset,
          child: Pressable(
            onTap: onPickPhoto,
            semanticLabel: pickLabel,
            // Only the gradient and the ring: `.camb` has no glass highlight
            // or drop shadow.
            child: Container(
              width: AppSize.photoBadge,
              height: AppSize.photoBadge,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: Css.linear(180, const [AppColors.darkTop, AppColors.darkBottom]),
                boxShadow: const [BoxShadow(color: AppColors.white, spreadRadius: _badgeRing)],
              ),
              alignment: Alignment.center,
              child: const LineIcon(LineGlyph.camera, size: 20, strokeWidth: 2.2, color: AppColors.lime),
            ),
          ),
        ),
      ],
    );
  }
}
