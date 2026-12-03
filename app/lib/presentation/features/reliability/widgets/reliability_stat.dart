import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/surface.dart';
import 'measured_value.dart';
import 'split_tag.dart';

/// `.stat2`: a headline number with its title, an optional explanation and
/// its split tag. [highlighted] is `.stat2.hl`, the 2 px ink border that
/// marks field accuracy as the number that matters.
class ReliabilityStat extends StatelessWidget {
  const ReliabilityStat({
    super.key,
    required this.title,
    required this.value,
    required this.tag,
    this.explanation,
    this.sampleNote,
    this.highlighted = false,
  });

  final String title;
  final String? explanation;

  /// Null shows "Not measured yet".
  final String? value;
  final String tag;

  /// "1189 photos": how much evidence is behind [value].
  final String? sampleNote;
  final bool highlighted;

  static const _gap = 10.0;
  static const _padding = 18.0;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final children = <Widget>[
      Text(title, style: AppType.value(lang)),
      if (explanation != null) Text(explanation!, style: AppType.label(lang)),
      MeasuredValue(value, large: true),
      if (sampleNote != null) Text(sampleNote!, style: AppType.label(lang)),
      SplitTag(tag),
    ];
    return Semantics(
      container: true,
      label: [title, ?explanation, value ?? context.l10n.reliabilityNotMeasured, ?sampleNote, tag].join('. '),
      child: ExcludeSemantics(
        child: Surface(
          recipe: highlighted ? AppSurfaces.glass.withBorder(AppColors.ink) : AppSurfaces.glass,
          borderWidth: highlighted ? 2 : 1,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          padding: const EdgeInsets.all(_padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: _gap), children[i]],
            ],
          ),
        ),
      ),
    );
  }
}
