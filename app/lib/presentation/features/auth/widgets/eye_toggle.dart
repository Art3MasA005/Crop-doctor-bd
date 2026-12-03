import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';

/// 46 px round button that shows or hides the password.
class EyeToggle extends StatelessWidget {
  const EyeToggle({super.key, required this.visible, required this.onToggle});

  final bool visible;
  final VoidCallback onToggle;

  static const size = 46.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Pressable(
      onTap: onToggle,
      selected: visible,
      semanticLabel: visible ? l10n.hidePassword : l10n.showPassword,
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: LineIcon(
            visible ? LineGlyph.eyeOff : LineGlyph.eye,
            size: 22,
            strokeWidth: 2,
            color: AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}
