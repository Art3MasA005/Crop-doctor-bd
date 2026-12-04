import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/entities/scan_record.dart';
import '../theme/app_colors.dart';

/// The picture of a saved scan: the photo the farmer took, or (sample data
/// only) a leaf cut-out with the prototype's soft drop shadow.
///
/// The cut-out slots on Home are shaped for a leaf with no background. A
/// real photo is a rectangle with one, so with [shadow] it is shown as a
/// square print instead: rounded, white-ringed, with the cut-out's shadow,
/// so it sits in the slot rather than spilling over the card's text.
class ScanArt extends StatelessWidget {
  const ScanArt({super.key, required this.image, this.shadow = true, this.fit = BoxFit.contain, this.overlay});

  final ScanImage image;
  final bool shadow;
  final BoxFit fit;

  /// Laid over a photo inside its own clip (the result screen's Grad-CAM
  /// spotlight), so it lines up with the picture however it is framed.
  /// Ignored for cut-outs.
  final Widget? overlay;

  /// CSS `drop-shadow(0 14px 12px rgba(40,60,20,.22))`: blur 12 is sigma 6.
  static const _shadowOffset = Offset(0, 14);
  static const _shadowSigma = 6.0;

  @override
  Widget build(BuildContext context) => switch (image) {
    PhotoScanImage(:final path) =>
      shadow
          ? _PhotoPrint(file: File(path), overlay: overlay)
          : Stack(fit: StackFit.expand, children: [Image.file(File(path), fit: BoxFit.cover), ?overlay]),
    IllustrationScanImage(:final assetPath) =>
      shadow
          ? Stack(
              fit: StackFit.expand,
              children: [
                Transform.translate(
                  offset: _shadowOffset,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: _shadowSigma,
                      sigmaY: _shadowSigma,
                      tileMode: TileMode.decal,
                    ),
                    child: SvgPicture.asset(
                      assetPath,
                      fit: fit,
                      colorFilter: const ColorFilter.mode(AppColors.cutoutShadow, BlendMode.srcIn),
                    ),
                  ),
                ),
                SvgPicture.asset(assetPath, fit: fit),
              ],
            )
          : SvgPicture.asset(assetPath, fit: fit),
  };
}

class _PhotoPrint extends StatelessWidget {
  const _PhotoPrint({required this.file, this.overlay});

  final File file;
  final Widget? overlay;

  static const _ring = 3.0;
  static const _radiusShare = 0.2;

  /// Slightly below centre, where a leaf cut-out's weight sits.
  static const _alignment = Alignment(0, 0.35);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = constraints.biggest.shortestSide;
      final radius = BorderRadius.circular(side * _radiusShare);
      return Align(
        alignment: _alignment,
        child: Container(
          width: side,
          height: side,
          padding: const EdgeInsets.all(_ring),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: radius,
            boxShadow: const [BoxShadow(color: AppColors.cutoutShadow, offset: ScanArt._shadowOffset, blurRadius: 12)],
          ),
          child: ClipRRect(
            borderRadius: radius - const BorderRadius.all(Radius.circular(_ring)),
            child: Stack(
              fit: StackFit.expand,
              children: [Image.file(file, fit: BoxFit.cover, gaplessPlayback: true), ?overlay],
            ),
          ),
        ),
      );
    },
  );
}
