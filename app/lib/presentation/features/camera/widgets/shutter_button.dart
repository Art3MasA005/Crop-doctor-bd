import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_motion.dart';
import '../../../widgets/pressable.dart';

/// `.shutter`: 86 circle with a 4 px ink ring around a 66 lime centre.
/// Disabled (no camera), the ring is track grey and the centre pill grey.
class ShutterButton extends StatelessWidget {
  const ShutterButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  static const size = 86.0;
  static const _ring = 4.0;
  static const _centre = 66.0;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Pressable(
      onTap: onPressed,
      semanticLabel: context.l10n.takePhoto,
      child: AnimatedContainer(
        duration: AppDurations.colorChange,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: enabled ? AppColors.ink : AppColors.track, width: _ring),
        ),
        alignment: Alignment.center,
        child: AnimatedContainer(
          duration: AppDurations.colorChange,
          width: _centre,
          height: _centre,
          decoration: BoxDecoration(shape: BoxShape.circle, color: enabled ? AppColors.lime : AppColors.pill),
        ),
      ),
    );
  }
}
