import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// How starting the camera went.
enum CameraStart {
  ready,

  /// The farmer said no to the camera permission (now or earlier).
  denied,

  /// No usable camera, or it failed to open.
  unavailable,
}

/// The back camera, as the camera screen needs it.
///
/// The screen depends on this, not on the camera plugin, so the plugin stays
/// in one adapter and widget tests can show a still scene instead.
abstract interface class LeafCamera {
  /// Opens the camera, asking for the permission if it has not been given.
  Future<CameraStart> start();

  /// The live picture, filling its box edge to edge (cropped, not squashed).
  /// Only valid after [start] returned [CameraStart.ready].
  Widget buildPreview();

  /// Turns the torch on or off. Returns whether the torch is now on: false if
  /// this camera has none.
  Future<bool> setTorch({required bool on});

  /// Takes a photo and returns it as an encoded JPEG.
  Future<Uint8List> capture();

  /// Freezes or resumes the preview while a result is on screen.
  Future<void> pausePreview();
  Future<void> resumePreview();

  /// Releases the camera. [start] may be called again afterwards.
  Future<void> stop();
}

/// Picks a photo from the phone's gallery.
abstract interface class GalleryPicker {
  /// The chosen photo as encoded bytes, or null if the farmer backed out.
  Future<Uint8List?> pick();
}

/// What the app can do after the camera permission was refused.
abstract interface class CameraPermissionHelp {
  /// Whether Android will still show its permission dialog. False once the
  /// farmer refused twice or chose "Don't ask again"; the only way back is
  /// the app's system settings page.
  Future<bool> canAskAgain();

  /// Opens this app's page in system settings.
  Future<void> openAppSettings();
}
