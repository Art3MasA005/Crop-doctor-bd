import 'dart:typed_data';

/// Keeps the profile photo on this phone, separate from scan photos.
abstract interface class ProfilePhotoStore {
  /// Turns [picked] into the stored profile photo (centre-cropped square,
  /// 320 x 320, JPEG .86, per the handoff) and returns its path.
  ///
  /// Throws [ProfilePhotoRejected] when [picked] is not a picture.
  Future<String> saveSquare(Uint8List picked);

  /// Deletes a photo saved earlier. A file that is already gone is fine.
  Future<void> delete(String path);
}

/// Why a picked file could not become a profile photo. The two get different
/// toasts in the handoff: "Please choose an image" and "Couldn't open that image".
enum PhotoRejection {
  /// Not an image format at all.
  notAnImage,

  /// Looks like an image but would not decode.
  unreadable,
}

class ProfilePhotoRejected implements Exception {
  const ProfilePhotoRejected(this.reason);

  final PhotoRejection reason;

  @override
  String toString() => 'ProfilePhotoRejected($reason)';
}
