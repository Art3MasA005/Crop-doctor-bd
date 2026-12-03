import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../../../domain/entities/crop.dart';
import '../../../../domain/entities/scan_record.dart';
import '../../../theme/app_colors.dart';
import '../../result/scan_result_view.dart';

/// The result shown in place of the camera. Back (the button or the system
/// gesture) retakes rather than leaving, as the prototype's back arrow does.
class CameraResult extends StatelessWidget {
  const CameraResult({
    super.key,
    required this.record,
    required this.chosenCrop,
    required this.photo,
    required this.onRetake,
    required this.onHome,
    required this.onDetails,
  });

  final ScanRecord record;
  final Crop? chosenCrop;
  final Uint8List? photo;
  final VoidCallback onRetake;
  final VoidCallback onHome;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) => didPop ? null : onRetake(),
    child: ColoredBox(
      color: AppColors.background,
      child: ScanResultView(
        record: record,
        chosenCrop: chosenCrop,
        photoBytes: photo,
        onBack: onRetake,
        onRetake: onRetake,
        onHome: onHome,
        onDetails: onDetails,
      ),
    ),
  );
}
