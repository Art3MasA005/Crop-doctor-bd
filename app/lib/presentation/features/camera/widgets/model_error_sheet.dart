import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/glass_sheet.dart';
import '../../../widgets/line_icon.dart';

/// `.sheet.err`: "Model could not start" and "Try again". The exception
/// text is never shown (handoff, "Model error").
class ModelErrorSheet extends StatelessWidget {
  const ModelErrorSheet({super.key, required this.onRetry});

  final VoidCallback onRetry;

  static const _circle = 64.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GlassSheet(
      padding: EdgeInsets.fromLTRB(20, 26, 20, 22 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: _circle,
                height: _circle,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.cautionTint),
                alignment: Alignment.center,
                child: const LineIcon(LineGlyph.alert, size: 30, strokeWidth: 2.2),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(l10n.modelCouldNotStart, style: AppType.sheetTitle(context.appLanguage)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          AppButton(
            label: l10n.tryAgain,
            icon: const ButtonIcon(LineGlyph.refresh, size: 22, strokeWidth: 2.2),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
