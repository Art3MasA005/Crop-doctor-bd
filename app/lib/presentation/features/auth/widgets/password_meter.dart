import 'package:flutter/widgets.dart';

import '../../../../domain/validation/password_strength.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_typography.dart';

/// 120 wide, three 6 px segments (gap 4), filled ink up to the strength,
/// with Weak / Good / Strong beside it. Segment colour changes take 300 ms.
class PasswordMeter extends StatelessWidget {
  const PasswordMeter({super.key, required this.strength});

  final PasswordStrength strength;

  static const width = 120.0;
  static const height = 6.0;
  static const gap = 4.0;

  String? _label(BuildContext context) {
    final l10n = context.l10n;
    return switch (strength) {
      PasswordStrength.none => null,
      PasswordStrength.weak => l10n.passwordWeak,
      PasswordStrength.good => l10n.passwordGood,
      PasswordStrength.strong => l10n.passwordStrong,
    };
  }

  @override
  Widget build(BuildContext context) {
    final label = _label(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Row(
      children: [
        SizedBox(
          width: width,
          child: Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                Expanded(
                  child: AnimatedContainer(
                    duration: reduceMotion ? Duration.zero : AppDurations.colorChange,
                    curve: Curves.ease,
                    height: height,
                    decoration: BoxDecoration(
                      color: i < strength.segments ? AppColors.ink : AppColors.track,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        // An empty label takes no height, as the prototype's empty span.
        if (label != null) ...[
          const SizedBox(width: 12),
          Semantics(liveRegion: true, child: Text(label, style: AppType.meterLabel(context.appLanguage))),
        ],
      ],
    );
  }
}
