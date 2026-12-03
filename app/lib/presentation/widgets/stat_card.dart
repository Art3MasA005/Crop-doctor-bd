import 'package:flutter/widgets.dart';

import '../theme/app_layout.dart';
import '../theme/app_surfaces.dart';
import 'surface.dart';

/// `.stat2`: glass card, radius 28, padding 18, children 10 apart (Settings'
/// account and language cards, and the reliability numbers).
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.children});

  final List<Widget> children;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) => Surface(
    recipe: AppSurfaces.glass,
    borderRadius: BorderRadius.circular(AppRadius.tile),
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: _gap), children[i]],
      ],
    ),
  );
}
