import 'dart:io';

import 'package:flutter/widgets.dart';

import '../../domain/entities/app_user.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/css.dart';
import 'line_icon.dart';

/// Circle with the user's photo, else their initial on lime, else (guest) a
/// person icon on white glass. 3 px white ring and a soft shadow.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.user, required this.size});

  final AppUser? user;
  final double size;

  static const ring = 3.0;

  @override
  Widget build(BuildContext context) {
    final user = this.user;
    final photo = user?.photoPath;
    final Gradient background = user == null
        ? Css.linear(135, const [AppColors.guestAvatarTop, AppColors.guestAvatarBottom])
        // White .6 -> 0 at 55%, painted over the lime base below.
        : Css.linear(135, const [AppColors.limeGlassSheen, AppColors.clearWhite], const [0, 0.55]);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          Css.shadow(0, 12, 22, -14, AppColors.avatarShadow),
          const BoxShadow(color: AppColors.avatarRing, spreadRadius: ring),
        ],
      ),
      child: ClipOval(
        child: DecoratedBox(
          decoration: BoxDecoration(color: AppColors.lime, gradient: user == null ? background : null),
          child: switch ((user, photo)) {
            // A guest, or someone signed in without a name: a person icon.
            (null, _) || (AppUser(initial: ''), null) => Center(
              child: LineIcon(
                LineGlyph.person,
                size: (size * 0.5).roundToDouble(),
                strokeWidth: 2,
                color: AppColors.inkSoft,
              ),
            ),
            (_, final String path) => Image.file(File(path), fit: BoxFit.cover, width: size, height: size),
            (final AppUser u, null) => DecoratedBox(
              decoration: BoxDecoration(gradient: background),
              child: Center(child: Text(u.initial, style: AppType.avatarInitial(size))),
            ),
          },
        ),
      ),
    );
  }
}
