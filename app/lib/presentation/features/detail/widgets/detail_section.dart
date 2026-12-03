import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/surface.dart';

/// `.dsec`: a glass card (radius 28, padding 18) with a heading and its
/// content, 12 apart.
class DetailSection extends StatelessWidget {
  const DetailSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  static const _radius = 28.0;
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) => Surface(
    recipe: AppSurfaces.glass,
    borderRadius: BorderRadius.circular(_radius),
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: AppType.sectionTitle(context.appLanguage))),
        for (final child in children) ...[const SizedBox(height: _gap), child],
      ],
    ),
  );
}
