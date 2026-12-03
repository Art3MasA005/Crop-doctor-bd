import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/line_icon.dart';

/// `.chk`: a 24 px ink checkbox and its label; the whole row is the target
/// (at least 44 high).
class TermsCheckbox extends StatelessWidget {
  const TermsCheckbox({super.key, required this.checked, required this.onChanged});

  final bool checked;
  final ValueChanged<bool> onChanged;

  static const box = 24.0;

  @override
  Widget build(BuildContext context) {
    // Like the prototype's native checkbox, it does not turn red on error;
    // only the message below appears.
    final borderColor = checked ? AppColors.ink : AppColors.placeholder;
    return Semantics(
      checked: checked,
      label: context.l10n.acceptTerms,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!checked),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.linkMinHeight),
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.colorChange,
                  width: box,
                  height: box,
                  decoration: BoxDecoration(
                    color: checked ? AppColors.ink : AppColors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: borderColor, width: AppSize.inputBorder),
                  ),
                  child: checked
                      ? const Center(child: LineIcon(LineGlyph.check, size: 18, strokeWidth: 3, color: AppColors.white))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(context.l10n.acceptTerms, style: AppType.checkboxLabel(context.appLanguage))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
