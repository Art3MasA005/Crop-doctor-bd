import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import 'leaf_camera.dart';

/// [LeafCamera] on the `camera` plugin (CameraX on Android).
class PluginLeafCamera implements LeafCamera {
  CameraController? _controller;

  /// 1080p: plenty for a 224 px model input and a sharp photo in History,
  /// and small enough that decoding it for the model stays quick.
  static const _resolution = ResolutionPreset.veryHigh;

  /// Error codes the plugin uses for a refused permission.
  static const _deniedCodes = {'CameraAccessDenied', 'CameraAccessDeniedWithoutPrompt', 'CameraAccessRestricted'};

  @override
  Future<CameraStart> start() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return CameraStart.unavailable;
      final back = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);
      final controller = CameraController(
        back,
        _resolution,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off).catchError((Object _) {});
      _controller = controller;
      return CameraStart.ready;
    } on CameraException catch (e) {
      debugPrint('Camera start failed: ${e.code}');
      return _deniedCodes.contains(e.code) ? CameraStart.denied : CameraStart.unavailable;
    }
  }

  @override
  Widget buildPreview() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return const SizedBox.expand();
    // previewSize is in sensor orientation (landscape); the phone is upright.
    final size = controller.value.previewSize!;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: size.height, height: size.width, child: CameraPreview(controller)),
      ),
    );
  }

  @override
  Future<bool> setTorch({required bool on}) async {
    final controller = _controller;
    if (controller == null) return false;
    try {
      await controller.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      return on;
    } on CameraException {
      return false;
    }
  }

  @override
  Future<Uint8List> capture() async {
    final controller = _controller;
    if (controller == null) throw StateError('Camera not started');
    final file = await controller.takePicture();
    return file.readAsBytes();
  }

  @override
  Future<void> pausePreview() async => _controller?.pausePreview();

  @override
  Future<void> resumePreview() async => _controller?.resumePreview();

  @override
  Future<void> stop() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }
}

/// [GalleryPicker] on `image_picker`.
class PluginGalleryPicker implements GalleryPicker {
  const PluginGalleryPicker();

  /// Gallery photos can be 12 MP or more; 2048 px keeps decoding for the
  /// model quick while leaving the downscale to 224 px to the model's own
  /// antialiased resize.
  static const _maxSide = 2048.0;

  @override
  Future<Uint8List?> pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: 95,
    );
    return file?.readAsBytes();
  }
}

/// [CameraPermissionHelp] over a small channel in MainActivity.kt.
class ChannelCameraPermissionHelp implements CameraPermissionHelp {
  const ChannelCameraPermissionHelp();

  static const _channel = MethodChannel('crop_doctor/permissions');

  @override
  Future<bool> canAskAgain() async => await _channel.invokeMethod<bool>('canAskCameraAgain') ?? false;

  @override
  Future<void> openAppSettings() => _channel.invokeMethod<void>('openAppSettings');
}
