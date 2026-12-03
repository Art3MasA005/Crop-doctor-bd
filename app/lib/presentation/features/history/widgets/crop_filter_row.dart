import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/crop.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_layout.dart';
import '../../home/widgets/crop_chip.dart';
import '../state/history_filter.dart';

/// All, Rice, Potato, Tomato, Corn: text-only chips in a sideways-scrolling
/// row, placed full-bleed like Home's (`margin: 0 -20px; padding: 2px 20px`).
class CropFilterRow extends ConsumerWidget {
  const CropFilterRow({super.key});

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(historyFilterProvider).crop;
    final options = <Crop?>[null, ...Crop.values];
    return Semantics(
      label: context.l10n.filterByCrop,
      container: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenSide, vertical: 2),
        child: Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              CropChip(
                crop: options[i],
                selected: options[i] == selected,
                withIcon: false,
                label: options[i] == null ? context.l10n.filterAll : null,
                onTap: () => ref.read(historyFilterProvider.notifier).select(options[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
