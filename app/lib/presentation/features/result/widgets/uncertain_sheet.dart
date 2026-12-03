import 'package:flutter/widgets.dart';

import '../../../../domain/entities/crop.dart';
import '../../../../domain/entities/scan_record.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../motion/entrance_stagger.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/crop_icon.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/status_icon.dart';
import '../../../widgets/surface.dart';
import 'result_pill.dart';
import 'result_sheet_frame.dart';

/// `uncertainSheet`: the app declines to name a disease. The three reasons
/// keep their own title, reason, tips and actions (they are never merged):
///
/// - Not sure: tips, Retake, and Show anyway when there is a best guess.
/// - Not a leaf: tips and Retake.
/// - Crop not supported: the four supported crops and Back to Home.
class UncertainSheet extends StatelessWidget {
  const UncertainSheet({
    super.key,
    required this.reason,
    required this.canShowAnyway,
    required this.onRetake,
    required this.onShowAnyway,
    required this.onHome,
  });

  final RefusalReason reason;
  final bool canShowAnyway;
  final VoidCallback onRetake;
  final VoidCallback onShowAnyway;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final unsupported = reason == RefusalReason.unsupportedCrop;
    final why = switch (reason) {
      RefusalReason.notSure => l10n.notSureReason,
      RefusalReason.notALeaf => l10n.notALeafReason,
      RefusalReason.unsupportedCrop => l10n.unsupportedReason,
    };
    final tips = switch (reason) {
      RefusalReason.notSure => [l10n.tipHoldStill, l10n.tipAvoidShadow, l10n.tipFillFrame],
      RefusalReason.notALeaf => [l10n.tipOneLeaf, l10n.tipNoSoil],
      RefusalReason.unsupportedCrop => const <String>[],
    };

    final body = <Widget>[
      _Header(reason: reason),
      Text(why, style: AppType.body(lang)),
      if (unsupported) const _SupportedCrops(),
      if (tips.isNotEmpty) Text(l10n.toRetake, style: AppType.tiny(lang)),
    ];

    return ResultSheetFrame(
      body: [
        for (var i = 0; i < body.length; i++) StaggerItem(index: i, child: body[i]),
        if (tips.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tips.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                StaggerItem(
                  index: body.length + i,
                  child: _Tip(number: i + 1, text: tips[i]),
                ),
              ],
            ],
          ),
      ],
      footer: [
        if (unsupported)
          AppButton(label: l10n.backToHome, onPressed: onHome)
        else
          AppButton(label: l10n.retake, icon: const ButtonIcon(LineGlyph.camera), onPressed: onRetake),
        if (reason == RefusalReason.notSure && canShowAnyway)
          AppButton(label: l10n.showAnyway, style: AppButtonStyle.outline, onPressed: onShowAnyway),
      ],
    );
  }
}

/// `.uhead`: a 64 circle with the status mark, then the title. Caution tint
/// for the refusals, pill grey for "not supported" (an info, not a warning).
class _Header extends StatelessWidget {
  const _Header({required this.reason});

  final RefusalReason reason;

  @override
  Widget build(BuildContext context) {
    final info = reason == RefusalReason.unsupportedCrop;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(shape: BoxShape.circle, color: info ? AppColors.pill : AppColors.cautionTint),
            alignment: Alignment.center,
            child: StatusIcon(info ? StatusKind.info : StatusKind.refusal, size: 38),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(context.l10n.refusalTitle(reason), style: AppType.uncertainTitle(context.appLanguage)),
            ),
          ),
        ],
      ),
    );
  }
}

/// `.tips .pill`: a numbered step, 66 high.
class _Tip extends StatelessWidget {
  const _Tip({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) => ResultPill(
    icon: null,
    blur: true,
    minHeight: 66,
    child: Row(
      children: [
        IconWell(size: 46, child: Text(localizedDigits(context, number.toString()), style: AppType.tipNumber)),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: AppType.body(context.appLanguage))),
      ],
    ),
  );
}

/// `.cgrid`: the four supported crops, two per row.
class _SupportedCrops extends StatelessWidget {
  const _SupportedCrops();

  @override
  Widget build(BuildContext context) {
    final rows = [
      [Crop.rice, Crop.potato],
      [Crop.tomato, Crop.corn],
    ];
    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: 10),
          Row(
            children: [
              for (var c = 0; c < rows[r].length; c++) ...[
                if (c > 0) const SizedBox(width: 10),
                Expanded(child: _CropCell(crop: rows[r][c])),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _CropCell extends StatelessWidget {
  const _CropCell({required this.crop});

  final Crop crop;

  @override
  Widget build(BuildContext context) {
    final recipe = AppSurfaces.glass;
    return Surface(
      recipe: recipe,
      borderRadius: BorderRadius.circular(30),
      padding: const EdgeInsets.only(left: 8, right: 14),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 60 - 2 * Surface.inset(recipe)),
        child: Row(
          children: [
            CropIcon(crop),
            const SizedBox(width: 10),
            Expanded(child: Text(context.l10n.crop(crop), style: AppType.cropGridLabel(context.appLanguage))),
          ],
        ),
      ),
    );
  }
}
