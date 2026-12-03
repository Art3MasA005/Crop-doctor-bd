import 'package:flutter/widgets.dart';

import '../l10n/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../theme/app_surfaces.dart';
import '../theme/app_typography.dart';
import 'line_icon.dart';
import 'pressable.dart';
import 'surface.dart';

enum NavDestination { home, history }

/// Floating glass bar, 14 in from the sides and bottom: Home, the lime Scan
/// pill, History.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.current,
    required this.onHome,
    required this.onScan,
    required this.onHistory,
  });

  final NavDestination current;
  final VoidCallback onHome;
  final VoidCallback onScan;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Surface(
      recipe: AppSurfaces.glass,
      borderRadius: BorderRadius.circular(AppRadius.nav),
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        height: AppSize.navHeight - 16 - 2 * Surface.inset(AppSurfaces.glass),
        child: Row(
          children: [
            Expanded(
              child: _NavItem(
                glyph: LineGlyph.home,
                label: l10n.navHome,
                selected: current == NavDestination.home,
                onTap: onHome,
              ),
            ),
            _ScanPill(label: l10n.navScan, onTap: onScan),
            Expanded(
              child: _NavItem(
                glyph: LineGlyph.clock,
                label: l10n.navHistory,
                selected: current == NavDestination.history,
                onTap: onHistory,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.glyph, required this.label, required this.selected, required this.onTap});

  final LineGlyph glyph;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    return Pressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      child: SizedBox(
        height: AppSize.navItemHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LineIcon(glyph, color: selected ? AppColors.ink : AppColors.inkSoft),
            // The bar's height is fixed, so at large system text sizes the
            // label shrinks just enough to fit rather than overflowing.
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: selected ? AppType.navLabelSelected(lang) : AppType.navLabelIdle(lang)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanPill extends StatelessWidget {
  const _ScanPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    semanticLabel: label,
    child: Surface(
      recipe: AppSurfaces.limeGlass,
      borderRadius: BorderRadius.circular(AppSize.navItemHeight / 2),
      padding: const EdgeInsets.only(left: 18, right: 24),
      child: SizedBox(
        height: AppSize.navItemHeight - 2 * Surface.inset(AppSurfaces.limeGlass),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LineIcon(LineGlyph.camera, size: 28, strokeWidth: 2),
            const SizedBox(width: 10),
            Text(label, style: AppType.scanLabel(context.appLanguage)),
          ],
        ),
      ),
    ),
  );
}
