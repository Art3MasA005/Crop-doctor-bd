import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_language.dart';
import '../../navigation/app_navigator.dart';
import '../../providers/home_providers.dart';
import '../../providers/scan_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import 'state/live_camera_controller.dart';
import 'state/scan_flow_controller.dart';
import 'widgets/camera_bottom_sheet.dart';
import 'widgets/camera_caption.dart';
import 'widgets/camera_result.dart';
import 'widgets/camera_top_bar.dart';
import 'widgets/capture_flash.dart';
import 'widgets/capture_press.dart';
import 'widgets/no_camera_panel.dart';
import 'widgets/viewfinder_brackets.dart';

/// Camera: live preview, Analysing, then the result in place.
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  /// Offsets below the prototype's `--top` (safe area + 6).
  static const bracketsTop = 90.0;
  static const captionTop = 400.0;

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> with WidgetsBindingObserver {
  final _shots = ValueNotifier<int>(0);
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _shots.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = ref.read(liveCameraProvider.notifier);
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      camera.pause();
    } else if (state == AppLifecycleState.resumed) {
      camera.resume();
    }
  }

  Future<void> _shoot() async {
    if (_busy) return;
    _busy = true;
    _shots.value++;
    try {
      final photo = await ref.read(liveCameraProvider.notifier).capture();
      await _check(photo);
    } on Object catch (error) {
      debugPrint('Capture failed: $error');
    } finally {
      _busy = false;
    }
  }

  Future<void> _pickFromGallery() async {
    if (_busy) return;
    _busy = true;
    try {
      final photo = await ref.read(galleryPickerProvider).pick();
      if (photo != null && mounted) {
        _shots.value++;
        await _check(photo);
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _check(Uint8List photo) async {
    final camera = ref.read(liveCameraProvider.notifier);
    await camera.holdPreview(paused: true);
    await ref.read(scanFlowProvider.notifier).check(photo);
    if (mounted && ref.read(scanFlowProvider).stage == ScanStage.live) await camera.holdPreview(paused: false);
  }

  void _retake() {
    ref.read(scanFlowProvider.notifier).retake();
    ref.read(liveCameraProvider.notifier).holdPreview(paused: false);
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(scanFlowProvider);
    final camera = ref.watch(liveCameraProvider);
    final crop = ref.watch(selectedCropProvider);
    // Start loading the model as soon as the camera opens.
    final model = ref.watch(classifierProvider);
    final modelFailed = flow.modelFailed || model.hasError;
    final live = flow.stage == ScanStage.live;
    final cameraOff = live && camera.blocked;
    final top = topInset(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final record = flow.record;
    if (flow.stage == ScanStage.result && record != null) {
      return CameraResult(
        record: record,
        chosenCrop: flow.chosenCrop,
        photo: flow.photo,
        onRetake: _retake,
        onHome: () => AppNavigator.closeCamera(context),
        onDetails: () => AppNavigator.openDetail(context, record, photoBytes: flow.photo),
      );
    }

    return PopScope(
      canPop: live,
      child: ColoredBox(
        color: AppColors.background,
        child: Stack(
          children: [
            if (!cameraOff)
              Positioned.fill(
                child: CapturePress(
                  shots: _shots,
                  child: Semantics(
                    image: true,
                    label: live ? context.l10n.livePreview : context.l10n.yourLeafPhoto,
                    child: switch (flow.stage) {
                      ScanStage.analysing when flow.photo != null => Image.memory(
                        flow.photo!,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                      _ when camera.access == CameraAccess.ready =>
                        ref.read(liveCameraProvider.notifier).camera.buildPreview(),
                      _ => const SizedBox.expand(),
                    },
                  ),
                ),
              ),
            if (cameraOff)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: NoCameraPanel.bottomGap + bottomInset,
                child: NoCameraPanel(
                  onUseGallery: _pickFromGallery,
                  onAllowCamera: ref.read(liveCameraProvider.notifier).allowCamera,
                ),
              ),
            if (!cameraOff)
              Positioned(
                top: top + CameraScreen.bracketsTop,
                left: 0,
                right: 0,
                child: Center(child: ViewfinderBrackets(scanning: flow.stage == ScanStage.analysing)),
              ),
            if (live && !cameraOff && !modelFailed)
              Positioned(
                top: top + CameraScreen.captionTop,
                left: 0,
                right: 0,
                child: const Center(child: CameraCaption()),
              ),
            Positioned(
              top: top,
              left: 16,
              right: 16,
              child: CameraTopBar(
                crop: crop,
                cameraOff: cameraOff,
                torchOn: camera.torchOn,
                onClose: () => AppNavigator.closeCamera(context),
                onTorch: ref.read(liveCameraProvider.notifier).toggleTorch,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CameraBottomSheet(
                stage: flow.stage,
                modelFailed: modelFailed,
                onShutter: camera.access == CameraAccess.ready ? _shoot : null,
                onGallery: _pickFromGallery,
                onHistory: () => AppNavigator.historyFromCamera(context),
                onRetryModel: ref.read(scanFlowProvider.notifier).retryModel,
              ),
            ),
            Positioned.fill(child: CaptureFlash(shots: _shots)),
          ],
        ),
      ),
    );
  }
}
