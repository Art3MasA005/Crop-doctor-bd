import 'package:flutter/widgets.dart';

import '../../../motion/sheet_entrance.dart';
import '../state/scan_flow_controller.dart';
import 'analysing_sheet.dart';
import 'camera_controls_sheet.dart';
import 'model_error_sheet.dart';

/// Whichever sheet the camera shows at the bottom: the controls, "Model
/// could not start", or Analysing. Each rises (or fades) in when it takes
/// over, keyed so a switch replays the entrance.
class CameraBottomSheet extends StatelessWidget {
  const CameraBottomSheet({
    super.key,
    required this.stage,
    required this.modelFailed,
    required this.onShutter,
    required this.onGallery,
    required this.onHistory,
    required this.onRetryModel,
  });

  final ScanStage stage;
  final bool modelFailed;

  /// Null while the camera is not ready: the shutter shows disabled.
  final VoidCallback? onShutter;
  final VoidCallback onGallery;
  final VoidCallback onHistory;
  final VoidCallback onRetryModel;

  @override
  Widget build(BuildContext context) => switch ((stage, modelFailed)) {
    (ScanStage.live, true) => SheetEntrance(
      key: const ValueKey('error'),
      kind: SheetEntranceKind.rise,
      child: ModelErrorSheet(onRetry: onRetryModel),
    ),
    (ScanStage.live, false) => SheetEntrance(
      key: const ValueKey('controls'),
      kind: SheetEntranceKind.rise,
      child: CameraControlsSheet(onShutter: onShutter, onGallery: onGallery, onHistory: onHistory),
    ),
    _ => const SheetEntrance(key: ValueKey('analysing'), kind: SheetEntranceKind.fade, child: AnalysingSheet()),
  };
}
