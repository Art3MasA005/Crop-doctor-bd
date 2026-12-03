import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../motion/entrance_stagger.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../widgets/ambient_background.dart';
import '../../../widgets/language_pill.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/round_icon_button.dart';

/// Profile's page: ambient background, Back and the language pill on top,
/// then [items] staggered in with the 18 gap. No nav bar, so the bottom
/// padding is the prototype's 40.
class ProfileScaffold extends StatelessWidget {
  const ProfileScaffold({super.key, required this.items, required this.onBack});

  final List<Widget> items;
  final VoidCallback onBack;

  static const _bottom = 40.0;

  @override
  Widget build(BuildContext context) {
    final all = [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RoundIconButton(glyph: LineGlyph.back, semanticLabel: context.l10n.back, onPressed: onBack),
          const LanguagePill(),
        ],
      ),
      ...items,
    ];
    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        children: [
          const Positioned.fill(child: AmbientBackground()),
          EntranceStagger(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpace.screenSide,
                topInset(context) + AppSpace.contentBelowTop,
                AppSpace.screenSide,
                _bottom + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < all.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpace.blockGap),
                    StaggerItem(index: i, child: all[i]),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
