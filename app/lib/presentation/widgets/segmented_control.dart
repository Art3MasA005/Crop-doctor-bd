import 'package:flutter/widgets.dart';

import '../l10n/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_surfaces.dart';
import '../theme/app_typography.dart';
import '../theme/css.dart';
import 'pressable.dart';
import 'surface.dart';

/// `.seg`: a glass track with a dark indicator that slides to the chosen
/// half (550 ms spring) while the labels cross-fade colour (300 ms).
///
/// Used for Organic | Chemical on the disease detail and, later, for
/// English | বাংলা in Settings.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    required this.semanticLabel,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  /// Names the whole control for screen readers ("Treatment type").
  final String semanticLabel;

  static const _padding = 6.0;
  static const _gap = 6.0;
  static const _trackRadius = 34.0;
  static const _segmentRadius = 28.0;
  static const _segmentMinHeight = 56.0;

  static final _indicator = BoxDecoration(
    gradient: Css.linear(180, const [AppColors.darkTop, AppColors.darkBottom]),
    borderRadius: BorderRadius.circular(_segmentRadius),
  );

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final lang = context.appLanguage;
    final index = values.indexOf(selected);

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Surface(
        recipe: AppSurfaces.glass,
        borderRadius: BorderRadius.circular(_trackRadius),
        padding: const EdgeInsets.all(_padding),
        child: LayoutBuilder(
          builder: (context, box) {
            final width = (box.maxWidth - _gap * (values.length - 1)) / values.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  left: index * (width + _gap),
                  top: 0,
                  bottom: 0,
                  width: width,
                  duration: reduce ? Duration.zero : AppDurations.segment,
                  curve: AppCurves.spring,
                  child: DecoratedBox(decoration: _indicator),
                ),
                Row(
                  children: [
                    for (var i = 0; i < values.length; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      SizedBox(
                        width: width,
                        child: Pressable(
                          selected: i == index,
                          onTap: () => onChanged(values[i]),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: _segmentMinHeight),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: reduce ? Duration.zero : AppDurations.colorChange,
                                style: AppType.segment(lang, i == index ? AppColors.white : AppColors.ink),
                                textAlign: TextAlign.center,
                                child: Text(labelOf(values[i])),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
