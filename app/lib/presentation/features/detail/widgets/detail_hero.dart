import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../../../domain/entities/scan_record.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_motion.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/round_icon_button.dart';
import '../../../widgets/scan_art.dart';

/// `.dhero`: the scanned leaf above the detail body, with Back.
///
/// The prototype paints a field behind a 230 x 240 cut-out; a real scan is
/// one photo, so the photo fills the hero instead (as on the result screen).
/// Either settles in: from translateY 30%, scale 1.35, opacity .6 to rest,
/// 750 ms ease.
class DetailHero extends StatefulWidget {
  const DetailHero({super.key, required this.image, required this.onBack, this.bytes});

  final ScanImage image;
  final VoidCallback onBack;

  /// The just-taken photo, when opened straight from the camera.
  final Uint8List? bytes;

  static const height = 310.0;
  static const _subjectWidth = 230.0;
  static const _subjectHeight = 240.0;

  @override
  State<DetailHero> createState() => _DetailHeroState();
}

class _DetailHeroState extends State<DetailHero> with SingleTickerProviderStateMixin {
  late final _settle = AnimationController(vsync: this, duration: AppDurations.settle);

  static const _fromScale = 1.35;
  static const _fromShift = 0.30;
  static const _fromOpacity = 0.6;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _settle.value = 1;
    } else if (_settle.isDismissed) {
      _settle.forward();
    }
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  Widget _settling(Widget child) => AnimatedBuilder(
    animation: _settle,
    child: child,
    builder: (context, child) {
      final s = AppCurves.ease.transform(_settle.value);
      return Opacity(
        opacity: _fromOpacity + (1 - _fromOpacity) * s,
        child: FractionalTranslation(
          translation: Offset(0, _fromShift * (1 - s)),
          child: Transform.scale(scale: _fromScale + (1 - _fromScale) * s, child: child),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final top = topInset(context);
    final bytes = widget.bytes;
    final illustration = widget.image is IllustrationScanImage && bytes == null;
    final picture = Semantics(
      image: true,
      label: context.l10n.yourLeafPhoto,
      child: bytes != null
          ? Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true)
          : ScanArt(image: widget.image, shadow: illustration),
    );

    return SizedBox(
      height: DetailHero.height,
      child: Stack(
        children: [
          if (illustration)
            Positioned(
              top: top + 6,
              left: 0,
              right: 0,
              height: DetailHero._subjectHeight,
              child: Center(
                child: SizedBox(width: DetailHero._subjectWidth, child: _settling(picture)),
              ),
            )
          else
            Positioned.fill(
              child: ClipRect(child: _settling(SizedBox.expand(child: picture))),
            ),
          Positioned(
            top: top,
            left: 16,
            child: RoundIconButton(glyph: LineGlyph.back, semanticLabel: context.l10n.back, onPressed: widget.onBack),
          ),
        ],
      ),
    );
  }
}
