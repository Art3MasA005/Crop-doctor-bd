import 'package:flutter/widgets.dart';

import '../l10n/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../theme/app_typography.dart';
import 'pressable.dart';

/// `.tlink`: 600 15 text with a 1.5 px underline 4 px below the baseline,
/// inside a 44 px tall touch target.
///
/// Drawn by hand because Flutter puts a text underline at the font's own
/// underline position and has no `text-underline-offset`.
class UnderlinedLink extends StatelessWidget {
  const UnderlinedLink({super.key, required this.label, required this.onTap, this.color = AppColors.ink});

  final String label;
  final VoidCallback onTap;
  final Color color;

  static const underlineOffset = 4.0;
  static const thickness = 1.5;

  @override
  Widget build(BuildContext context) {
    final style = AppType.textLink(context.appLanguage).copyWith(color: color, decoration: TextDecoration.none);
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      textHeightBehavior: DefaultTextHeightBehavior.maybeOf(context),
    )..layout();
    final baseline = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final width = painter.width;
    painter.dispose();

    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.linkMinHeight),
        child: Center(
          widthFactor: 1,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Text(label, style: style),
              Positioned(
                left: 0,
                width: width,
                top: baseline + underlineOffset,
                height: thickness,
                child: ColoredBox(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
