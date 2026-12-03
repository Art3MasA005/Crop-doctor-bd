import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_surfaces.dart';
import 'surface.dart';

/// `.tile-ic`: white .85 circle with an inner top highlight, holding an icon
/// on a lime card (Home's reliability tile, Settings' reliability card).
class IconWell extends StatelessWidget {
  const IconWell({super.key, required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) => Surface(
    recipe: const SurfaceRecipe(base: AppColors.iconWell, highlight: AppColors.white),
    borderRadius: BorderRadius.circular(size / 2),
    child: SizedBox.square(
      dimension: size,
      child: Center(child: child),
    ),
  );
}
