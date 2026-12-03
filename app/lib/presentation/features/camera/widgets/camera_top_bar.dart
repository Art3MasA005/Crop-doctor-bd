import 'package:flutter/widgets.dart';

import '../../../../domain/entities/crop.dart';
import '../../../l10n/app_language.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/round_icon_button.dart';
import 'crop_pill.dart';

/// `.ctop`: Close, the crop pill and the torch, 16 from the sides. With the
/// camera off only Close remains.
class CameraTopBar extends StatelessWidget {
  const CameraTopBar({
    super.key,
    required this.crop,
    required this.cameraOff,
    required this.torchOn,
    required this.onClose,
    required this.onTorch,
  });

  final Crop? crop;
  final bool cameraOff;
  final bool torchOn;
  final VoidCallback onClose;
  final VoidCallback onTorch;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RoundIconButton(glyph: LineGlyph.close, semanticLabel: l10n.closeCamera, onPressed: onClose),
        if (!cameraOff) ...[
          const SizedBox(width: _gap),
          Flexible(child: CropPill(crop: crop)),
          const SizedBox(width: _gap),
          RoundIconButton(
            glyph: LineGlyph.flash,
            strokeWidth: 2.2,
            semanticLabel: l10n.torch,
            active: torchOn,
            onPressed: onTorch,
          ),
        ],
      ],
    );
  }
}
