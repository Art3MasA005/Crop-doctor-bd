import 'package:flutter/widgets.dart';

import '../../l10n/app_language.dart';
import '../../theme/app_typography.dart';
import 'splash_timeline_values.dart';

/// "Crop Doctor", one glyph per letter rising into place, then the tagline
/// fading in 8 px below.
class SplashWordmark extends StatelessWidget {
  const SplashWordmark({super.key, required this.values});

  final SplashTimelineValues values;

  /// Column gap 22 minus the second line's -14 margin.
  static const taglineGap = 8.0;
  static const letterRise = 16.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final letters = l10n.appNameLatin.split('');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: l10n.appNameLatin,
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < letters.length; i++)
                Opacity(
                  opacity: values.character(i),
                  child: Transform.translate(
                    offset: Offset(0, letterRise * (1 - values.character(i))),
                    child: Text(letters[i], style: AppType.splashName),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: taglineGap),
        Opacity(
          opacity: values.subtitle,
          child: Text(
            l10n.splashTagline,
            textAlign: TextAlign.center,
            style: AppType.splashTagline(context.appLanguage),
          ),
        ),
      ],
    );
  }
}
