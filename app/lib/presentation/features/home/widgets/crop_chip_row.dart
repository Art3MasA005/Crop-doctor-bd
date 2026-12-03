import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/crop.dart';
import '../../../l10n/app_language.dart';
import '../../../providers/home_providers.dart';
import '../../../theme/app_layout.dart';
import 'crop_chip.dart';

/// Auto, Rice, Potato, Tomato, Corn in a row that scrolls sideways.
///
/// Placed full-bleed by the screen (no side padding around it); the 20 px
/// side inset lives inside the scroll, like the prototype's
/// `margin: 0 -20px; padding: 2px 20px`.
class CropChipRow extends ConsumerWidget {
  const CropChipRow({super.key, required this.onCropChosen, this.placement = CropChipPlacement.home});

  /// Called after a chip selects its crop (Home then opens the camera).
  final ValueChanged<Crop?> onCropChosen;
  final CropChipPlacement placement;

  static const _gap = 10.0;

  /// Home: `padding: 2px 20px`. Camera sheet: `padding: 0 16px`.
  EdgeInsets get _padding => placement == CropChipPlacement.home
      ? const EdgeInsets.symmetric(horizontal: AppSpace.screenSide, vertical: 2)
      : const EdgeInsets.symmetric(horizontal: 16);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCropProvider);
    final options = <Crop?>[null, ...Crop.values];
    return Semantics(
      label: context.l10n.chooseCrop,
      container: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: _padding,
        child: Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              CropChip(
                crop: options[i],
                selected: options[i] == selected,
                placement: placement,
                onTap: () {
                  ref.read(selectedCropProvider.notifier).select(options[i]);
                  onCropChosen(options[i]);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
