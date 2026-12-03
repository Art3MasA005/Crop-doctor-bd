import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/entities/crop.dart';

/// Round crop illustration (its own tinted circle is part of the asset).
/// A null [crop] is the Auto-detect icon.
class CropIcon extends StatelessWidget {
  const CropIcon(this.crop, {super.key, this.size = 44});

  final Crop? crop;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/svg/crop-${crop?.name ?? 'auto'}.svg',
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}
