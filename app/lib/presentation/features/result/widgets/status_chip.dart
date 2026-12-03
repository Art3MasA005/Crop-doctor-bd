import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/status_icon.dart';

/// `.status`: "Disease found" in red on a red tint, or "Healthy leaf" in
/// green on a green tint. Semantic colour appears only on a diagnosis, and
/// always with its icon and words.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.healthy});

  final bool healthy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = healthy ? AppColors.healthy : AppColors.disease;
    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: healthy ? AppColors.healthyTint : AppColors.diseaseTint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StatusIcon(healthy ? StatusKind.healthy : StatusKind.disease),
              const SizedBox(width: 8),
              Text(
                healthy ? l10n.statusHealthyLeaf : l10n.statusDiseaseFound,
                style: AppType.statusChip(context.appLanguage, color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
