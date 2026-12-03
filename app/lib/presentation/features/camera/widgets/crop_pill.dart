import 'package:flutter/widgets.dart';

import '../../../../domain/entities/crop.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/crop_icon.dart';
import '../../../widgets/surface.dart';

/// `.cpill`: the chosen crop (or "Auto-detect") in the camera's top row.
/// When the crop changes, the content swaps and the pill pops from .9 with
/// a 450 ms spring.
class CropPill extends StatefulWidget {
  const CropPill({super.key, required this.crop});

  final Crop? crop;

  static const minHeight = 44.0;
  static const _popFrom = 0.9;
  static const _popDuration = Duration(milliseconds: 450);

  @override
  State<CropPill> createState() => _CropPillState();
}

class _CropPillState extends State<CropPill> with SingleTickerProviderStateMixin {
  late final _pop = AnimationController(vsync: this, duration: CropPill._popDuration, value: 1);

  @override
  void didUpdateWidget(CropPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.crop != widget.crop && !MediaQuery.disableAnimationsOf(context)) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final crop = widget.crop;
    final recipe = AppSurfaces.glass;
    return AnimatedBuilder(
      animation: _pop,
      builder: (context, child) => Transform.scale(
        scale: CropPill._popFrom + (1 - CropPill._popFrom) * AppCurves.spring.transform(_pop.value),
        child: child,
      ),
      child: Surface(
        recipe: recipe,
        borderRadius: BorderRadius.circular(24),
        padding: const EdgeInsets.fromLTRB(6, 4, 16, 4),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: CropPill.minHeight - 8 - 2 * Surface.inset(recipe)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CropIcon(crop, size: 34),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  crop == null ? l10n.cropAutoDetect : l10n.crop(crop),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.cropPill(context.appLanguage),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
