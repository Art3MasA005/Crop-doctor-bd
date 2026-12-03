import 'package:flutter/widgets.dart';

import '../../../../domain/entities/crop.dart';
import '../../../l10n/app_language.dart';
import '../../../widgets/glass_sheet.dart';
import '../../../widgets/line_icon.dart';
import '../../home/widgets/crop_chip.dart';
import '../../home/widgets/crop_chip_row.dart';
import 'shutter_button.dart';
import 'side_action.dart';

/// `.sheet.ctl`: crop chips, then Gallery | Shutter | History.
class CameraControlsSheet extends StatelessWidget {
  const CameraControlsSheet({super.key, required this.onShutter, required this.onGallery, required this.onHistory});

  /// Null while the camera is off or not yet open: the shutter is disabled.
  final VoidCallback? onShutter;
  final VoidCallback onGallery;
  final VoidCallback onHistory;

  static const _padding = 18.0;
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GlassSheet(
      padding: EdgeInsets.only(top: _padding, bottom: _padding + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CropChipRow(placement: CropChipPlacement.sheet, onCropChosen: (Crop? _) {}),
          const SizedBox(height: _gap),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SideAction(
                  glyph: LineGlyph.gallery,
                  label: l10n.gallery,
                  semanticLabel: l10n.pickFromGallery,
                  onPressed: onGallery,
                ),
                ShutterButton(onPressed: onShutter),
                SideAction(
                  glyph: LineGlyph.clock,
                  label: l10n.navHistory,
                  semanticLabel: l10n.navHistory,
                  onPressed: onHistory,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
