import 'package:flutter/widgets.dart';

import '../l10n/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../theme/app_surfaces.dart';
import '../theme/app_typography.dart';
import 'line_icon.dart';
import 'pressable.dart';
import 'pulsing_dots.dart';
import 'surface.dart';

enum AppButtonStyle {
  /// Dark gradient, 60 high, radius 30.
  primary,

  /// Glass with a 2 px ink border, 60 high, radius 30.
  outline,

  /// `.btn.danger`: white .75, 2 px red border, red label (Delete account).
  danger,

  /// Auth screens: flat ink, 56 high, radius 16, no shadow.
  authPrimary,

  /// Auth screens: white, 1.5 px grey border, 56 high, radius 16.
  authOutline,
}

/// An icon beside a button label (`.btn` gap 12).
class ButtonIcon {
  const ButtonIcon(this.glyph, {this.size = 24, this.strokeWidth = 2, this.after = false});

  final LineGlyph glyph;
  final double size;
  final double strokeWidth;

  /// After the label ("View details ->") instead of before it.
  final bool after;
}

/// Full-width button. While [loading], the label becomes pulsing dots and
/// taps are ignored.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.primary,
    this.loading = false,
    this.icon,
  });

  final String label;
  final ButtonIcon? icon;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final bool loading;

  bool get _auth => style == AppButtonStyle.authPrimary || style == AppButtonStyle.authOutline;
  bool get _dark => style == AppButtonStyle.primary || style == AppButtonStyle.authPrimary;

  SurfaceRecipe get _recipe => switch (style) {
    AppButtonStyle.primary => AppSurfaces.dark,
    AppButtonStyle.outline => AppSurfaces.glass.withBorder(AppColors.ink),
    AppButtonStyle.danger => const SurfaceRecipe(base: AppColors.dangerButtonFill, border: AppColors.disease),
    AppButtonStyle.authPrimary => const SurfaceRecipe(base: AppColors.ink),
    AppButtonStyle.authOutline => const SurfaceRecipe(base: AppColors.white, border: AppColors.authOutline),
  };

  double get _borderWidth => switch (style) {
    AppButtonStyle.outline || AppButtonStyle.danger => 2,
    AppButtonStyle.authOutline => AppSize.inputBorder,
    _ => 1,
  };

  /// Not in the handoff, which has no disabled button: Profile's Save for
  /// someone without an account needs to look unavailable, not broken.
  static const disabledOpacity = 0.45;

  @override
  Widget build(BuildContext context) {
    final textColor = _dark
        ? AppColors.white
        : style == AppButtonStyle.danger
        ? AppColors.disease
        : AppColors.ink;
    final button = Pressable(
      onTap: loading ? null : onPressed,
      semanticLabel: loading ? context.l10n.pleaseWait : label,
      child: Surface(
        recipe: _recipe,
        borderWidth: _borderWidth,
        borderRadius: BorderRadius.circular(_auth ? AppRadius.authButton : AppRadius.button),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                (_auth ? AppSize.authButtonHeight : AppSize.buttonHeight) -
                16 -
                2 * Surface.inset(_recipe, _borderWidth),
            minWidth: double.infinity,
          ),
          child: Center(
            child: loading ? PulsingDots(color: textColor) : _Label(label: label, icon: icon, color: textColor),
          ),
        ),
      ),
    );
    return onPressed == null && !loading ? Opacity(opacity: disabledOpacity, child: button) : button;
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.label, required this.icon, required this.color});

  final String label;
  final ButtonIcon? icon;
  final Color color;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: AppType.button(context.appLanguage).copyWith(color: color),
    );
    final icon = this.icon;
    if (icon == null) return text;
    final glyph = LineIcon(icon.glyph, size: icon.size, strokeWidth: icon.strokeWidth, color: color);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: icon.after
          ? [Flexible(child: text), const SizedBox(width: _gap), glyph]
          : [glyph, const SizedBox(width: _gap), Flexible(child: text)],
    );
  }
}
