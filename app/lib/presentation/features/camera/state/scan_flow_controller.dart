import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/crop.dart';
import '../../../../domain/entities/scan_record.dart';
import '../../../providers/home_providers.dart';
import '../../../providers/scan_providers.dart';
import '../../../theme/app_motion.dart';

/// The camera screen's modes. They swap in place (handoff: "same" transition);
/// only the sheet and the photo animate.
enum ScanStage { live, analysing, result }

class ScanFlowState {
  const ScanFlowState({
    this.stage = ScanStage.live,
    this.photo,
    this.record,
    this.chosenCrop,
    this.modelFailed = false,
  });

  final ScanStage stage;

  /// The photo being checked, shown frozen while the scan line sweeps.
  final Uint8List? photo;

  /// The saved result, once there is one.
  final ScanRecord? record;

  /// The crop chosen when the photo was taken, for the "This looks like
  /// Potato, not Rice" note. The prediction itself is never changed by it.
  final Crop? chosenCrop;

  /// The model could not start or could not run: the error sheet shows.
  final bool modelFailed;
}

class ScanFlowController extends AutoDisposeNotifier<ScanFlowState> {
  bool _disposed = false;

  @override
  ScanFlowState build() {
    ref.onDispose(() => _disposed = true);
    return const ScanFlowState();
  }

  /// Checks [photo]. The Analysing sheet stays at least as long as the
  /// design's 1400 ms, so a fast phone does not flash it.
  Future<void> check(Uint8List photo) async {
    if (state.stage != ScanStage.live) return;
    state = ScanFlowState(stage: ScanStage.analysing, photo: photo, chosenCrop: ref.read(selectedCropProvider));
    try {
      final results = await Future.wait<Object?>([
        ref.read(checkLeafProvider.future).then((checkLeaf) => checkLeaf(photo)),
        Future<void>.delayed(AppDurations.analysing),
      ]);
      if (_disposed) return;
      ref.invalidate(scanHistoryProvider);
      state = ScanFlowState(
        stage: ScanStage.result,
        photo: photo,
        record: results.first! as ScanRecord,
        chosenCrop: state.chosenCrop,
      );
    } on Object catch (error, stack) {
      // The farmer never sees the exception text (handoff, "Model error").
      debugPrint('Scan failed: $error\n$stack');
      if (_disposed) return;
      state = const ScanFlowState(modelFailed: true);
    }
  }

  /// "Retake", "Scan another leaf", or Back from a result: live again.
  void retake() => state = const ScanFlowState();

  /// "Try again" on the model error: load the model afresh.
  void retryModel() {
    ref.invalidate(classifierProvider);
    state = const ScanFlowState();
  }
}

final scanFlowProvider = AutoDisposeNotifierProvider<ScanFlowController, ScanFlowState>(ScanFlowController.new);
