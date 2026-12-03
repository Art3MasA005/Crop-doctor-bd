import 'package:flutter/widgets.dart';

import '../l10n/app_language.dart';
import '../motion/entrance_stagger.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../theme/app_typography.dart';
import 'ambient_background.dart';
import 'line_icon.dart';
import 'round_icon_button.dart';

/// The prototype's `subHead` page: Back, a big title, then [children] in a
/// staggered column (Reliability, Model info).
class SubPageScaffold extends StatelessWidget {
  const SubPageScaffold({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  static const _bottom = 40.0;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: RoundIconButton(
          glyph: LineGlyph.back,
          semanticLabel: context.l10n.back,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      Semantics(header: true, child: Text(title, style: AppType.screenTitle(context.appLanguage))),
      ...children,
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
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpace.blockGap),
                    StaggerItem(index: i, child: items[i]),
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
