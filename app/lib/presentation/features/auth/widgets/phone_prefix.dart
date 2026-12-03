import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_typography.dart';

/// `.pre`: "+880" with a 1.5 px divider on its right, 12 px in.
class PhonePrefix extends StatelessWidget {
  const PhonePrefix({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(right: 12),
    decoration: const BoxDecoration(
      border: Border(
        right: BorderSide(color: AppColors.inkHairline, width: AppSize.inputBorder),
      ),
    ),
    child: Text(context.l10n.phonePrefix, style: AppType.phonePrefix),
  );
}
