import 'package:flutter/widgets.dart';

import '../l10n/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../theme/app_surfaces.dart';
import '../theme/app_typography.dart';
import 'icon_circle.dart';
import 'line_icon.dart';
import 'pressable.dart';
import 'surface.dart';

/// `.list`: glass card, radius 28, rows split by 1 px lines (Profile links,
/// Settings).
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.rows});

  final List<ListRow> rows;

  @override
  Widget build(BuildContext context) => Surface(
    recipe: AppSurfaces.glass,
    borderRadius: BorderRadius.circular(AppRadius.tile),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: 1, child: ColoredBox(color: AppColors.line)),
          rows[i],
        ],
      ],
    ),
  );
}

/// `.li`: icon in a 46 pill circle, a value with an optional label under it,
/// an optional label on the right, and a chevron. At least 80 high.
///
/// Without [onTap] the row only states something (Settings' About): no
/// press feedback and no chevron, as the prototype's plain `div.li`.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.glyph,
    required this.title,
    this.onTap,
    this.subtitle,
    this.trailing,
    this.trailingStyle,
  });

  final LineGlyph glyph;
  final String title;
  final String? subtitle;
  final String? trailing;

  /// The Language row's right label is in the other language, so it takes
  /// that language's `.lbl` face.
  final TextStyle? trailingStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final onTap = this.onTap;
    final semanticLabel = [title, ?subtitle, ?trailing].join('. ');
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSize.listRowMinHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            IconCircle(glyph),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppType.value(lang)),
                  if (subtitle != null) Text(subtitle!, style: AppType.label(lang)),
                ],
              ),
            ),
            if (trailing != null) ...[
              Text(trailing!, style: trailingStyle ?? AppType.label(lang)),
              const SizedBox(width: 14),
            ],
            if (onTap != null) const LineIcon(LineGlyph.chevronRight, size: 22),
          ],
        ),
      ),
    );
    if (onTap == null) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: ExcludeSemantics(child: row),
      );
    }
    return Pressable(onTap: onTap, semanticLabel: semanticLabel, child: row);
  }
}
