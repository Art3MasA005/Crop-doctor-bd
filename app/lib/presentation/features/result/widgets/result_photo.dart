import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../../../domain/entities/scan_record.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_motion.dart';
import '../../../widgets/scan_art.dart';

/// The photo above a result sheet.
///
/// The prototype draws a leaf cut-out over a painted field; a real scan is
/// one photo, so the photo fills the area above the sheet (to the sheet's
/// rounded top). Both settle in the prototype's way: from translateY 30%,
/// scale 1.35 and opacity .6 to rest, 750 ms ease. When the sheet expands
/// the photo collapses to nothing and fades.
class ResultPhoto extends StatefulWidget {
  const ResultPhoto({
    super.key,
    required this.image,
    required this.sheetTop,
    required this.collapse,
    required this.dimmed,
    this.bytes,
    this.overlay,
  });

  final ScanImage image;

  /// Where the collapsed sheet starts. A photo runs under its rounded top
  /// so no gap shows at the corners; a cut-out uses the prototype's subject
  /// box (top + 6, height 36% - top + 22).
  final double sheetTop;

  /// 0 at rest, 1 when the sheet is expanded.
  final Animation<double> collapse;

  /// Opacity .55 while the app declines to name a disease.
  final bool dimmed;

  /// The just-taken photo, already in memory: shown instead of reading the
  /// saved file back, so the picture never blinks between the two.
  final Uint8List? bytes;

  /// Laid exactly over a real photo (never a cut-out), inside the photo's
  /// own clip and these transforms, so it settles and collapses with it.
  final Widget? overlay;

  @override
  State<ResultPhoto> createState() => _ResultPhotoState();
}

class _ResultPhotoState extends State<ResultPhoto> with SingleTickerProviderStateMixin {
  late final _settle = AnimationController(vsync: this, duration: AppDurations.settle);

  static const _fromScale = 1.35;
  static const _fromShift = 0.30;
  static const _fromOpacity = 0.6;
  static const _dim = 0.55;
  static const _dimDuration = Duration(milliseconds: 250);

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

  Widget get _picture {
    final bytes = widget.bytes;
    if (bytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true), ?widget.overlay],
      );
    }
    return ScanArt(image: widget.image, fit: BoxFit.contain, overlay: widget.overlay);
  }

  @override
  Widget build(BuildContext context) {
    final illustration = widget.image is IllustrationScanImage && widget.bytes == null;
    final top = topInset(context);
    return AnimatedOpacity(
      opacity: widget.dimmed ? _dim : 1,
      duration: _dimDuration,
      child: AnimatedBuilder(
        animation: Listenable.merge([_settle, widget.collapse]),
        builder: (context, child) {
          final s = AppCurves.ease.transform(_settle.value);
          final c = widget.collapse.value;
          // `.subject` for the sample cut-outs is 78% wide.
          final boxTop = illustration ? top + 6 : 0.0;
          final restHeight = illustration ? widget.sheetTop - top + 22 : widget.sheetTop + AppRadius.sheet;
          final boxHeight = restHeight * (1 - c);
          return Stack(
            children: [
              Positioned(
                top: boxTop,
                height: boxHeight,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: ((_fromOpacity + (1 - _fromOpacity) * s) * (1 - c)).clamp(0.0, 1.0),
                  child: FractionalTranslation(
                    translation: Offset(0, _fromShift * (1 - s)),
                    child: Transform.scale(scale: _fromScale + (1 - _fromScale) * s, child: child),
                  ),
                ),
              ),
            ],
          );
        },
        child: Semantics(
          image: true,
          label: context.l10n.yourLeafPhoto,
          child: illustration
              ? FractionallySizedBox(widthFactor: 0.78, child: _picture)
              : ClipRect(child: SizedBox.expand(child: _picture)),
        ),
      ),
    );
  }
}
