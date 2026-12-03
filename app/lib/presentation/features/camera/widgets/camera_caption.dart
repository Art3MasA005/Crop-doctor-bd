import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/surface.dart';

/// `.caption`: "Fill the frame with one leaf" in a glass pill under the
/// brackets.
class CameraCaption extends StatelessWidget {
  const CameraCaption({super.key});

  @override
  Widget build(BuildContext context) => Surface(
    recipe: AppSurfaces.glass,
    borderRadius: BorderRadius.circular(24),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    child: Text(
      context.l10n.cameraCaption,
      textAlign: TextAlign.center,
      style: AppType.cameraCaption(context.appLanguage),
    ),
  );
}
