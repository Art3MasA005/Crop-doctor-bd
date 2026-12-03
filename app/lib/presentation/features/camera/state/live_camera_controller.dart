import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../device/leaf_camera.dart';
import '../../../providers/scan_providers.dart';

enum CameraAccess {
  starting,
  ready,

  /// Released while the app is in the background.
  paused,
  denied,
  unavailable,
}

class LiveCameraState {
  const LiveCameraState({this.access = CameraAccess.starting, this.torchOn = false});

  final CameraAccess access;
  final bool torchOn;

  /// No permission: the "Camera is off" panel replaces the preview and the
  /// shutter is disabled. An unavailable camera is treated the same way, as
  /// the gallery is then the only way in.
  bool get blocked => access == CameraAccess.denied || access == CameraAccess.unavailable;

  LiveCameraState copyWith({CameraAccess? access, bool? torchOn}) =>
      LiveCameraState(access: access ?? this.access, torchOn: torchOn ?? this.torchOn);
}

/// Owns the camera for as long as the camera screen is open.
class LiveCameraController extends AutoDisposeNotifier<LiveCameraState> {
  late LeafCamera _camera;

  /// Bumped on every start and stop, so a slow start that finishes after the
  /// app was paused (or the screen closed) does not report a stale camera.
  int _generation = 0;
  bool _disposed = false;

  /// Set when "Allow camera" sent the farmer to system settings, so coming
  /// back retries the camera once, instead of every return to the app
  /// asking again.
  bool _sentToSettings = false;

  LeafCamera get camera => _camera;

  @override
  LiveCameraState build() {
    _camera = ref.read(leafCameraFactoryProvider)();
    ref.onDispose(() {
      _disposed = true;
      _generation++;
      _camera.stop();
    });
    Future.microtask(_start);
    return const LiveCameraState();
  }

  Future<void> _start() async {
    final generation = ++_generation;
    final result = await _camera.start();
    if (_disposed || generation != _generation) return;
    state = LiveCameraState(
      access: switch (result) {
        CameraStart.ready => CameraAccess.ready,
        CameraStart.denied => CameraAccess.denied,
        CameraStart.unavailable => CameraAccess.unavailable,
      },
    );
  }

  /// "Allow camera": shows Android's dialog again while it still can;
  /// after "Don't ask again" the app's settings page is the only way.
  Future<void> allowCamera() async {
    final help = ref.read(cameraPermissionHelpProvider);
    if (state.access == CameraAccess.denied && !await help.canAskAgain()) {
      _sentToSettings = true;
      await help.openAppSettings();
      return;
    }
    if (_disposed) return;
    state = const LiveCameraState();
    await _start();
  }

  /// The app went to the background: Android takes the camera away, so it
  /// is released now and opened again on [resume].
  Future<void> pause() async {
    if (state.access != CameraAccess.ready) return;
    _generation++;
    await _camera.stop();
    if (!_disposed) state = state.copyWith(access: CameraAccess.paused, torchOn: false);
  }

  /// Back in the foreground. A start still in progress (Android's permission
  /// dialog also sends the app through "inactive") is left to finish.
  Future<void> resume() async {
    final back = state.access == CameraAccess.paused || (_sentToSettings && state.blocked);
    if (!back) return;
    _sentToSettings = false;
    state = const LiveCameraState();
    await _start();
  }

  Future<void> toggleTorch() async {
    if (state.access != CameraAccess.ready) return;
    final on = await _camera.setTorch(on: !state.torchOn);
    if (!_disposed) state = state.copyWith(torchOn: on);
  }

  Future<Uint8List> capture() => _camera.capture();

  Future<void> holdPreview({required bool paused}) async {
    if (state.access != CameraAccess.ready) return;
    paused ? await _camera.pausePreview() : await _camera.resumePreview();
  }
}

final liveCameraProvider = AutoDisposeNotifierProvider<LiveCameraController, LiveCameraState>(LiveCameraController.new);
