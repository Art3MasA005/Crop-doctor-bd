import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Keeps the status bar readable once content scrolls under it.
///
/// Screens with a hero photo draw edge to edge, so without a scrim the clock
/// and the text scrolling beneath it overlap. It stays hidden while the photo
/// is under the status bar, so the photo is never tinted. Place it last in a
/// [Stack] that covers the screen.
class StatusBarScrim extends StatelessWidget {
  const StatusBarScrim({super.key, required this.controller, required this.contentTop});

  final ScrollController controller;

  /// Where the scrolling content (below the photo) starts, at offset zero.
  final double contentTop;

  /// The scrim fades out over this distance below the status bar.
  static const _fade = 16.0;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).top;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: inset + _fade,
      child: IgnorePointer(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, child) {
            final covered = controller.hasClients && controller.offset > contentTop - inset;
            return AnimatedOpacity(opacity: covered ? 1 : 0, duration: AppDurations.fade, child: child);
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [AppColors.background, AppColors.background, AppColors.backgroundClear],
                stops: [0, inset / (inset + _fade), 1],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
