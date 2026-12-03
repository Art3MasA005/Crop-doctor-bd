import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';

/// `.or`: hairline, "or", hairline, 12 apart.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(height: 1, child: ColoredBox(color: AppColors.inkHairline)),
    );
    return Row(
      children: [
        line,
        const SizedBox(width: 12),
        Text(context.l10n.or, style: AppType.dividerLabel(context.appLanguage)),
        const SizedBox(width: 12),
        line,
      ],
    );
  }
}
