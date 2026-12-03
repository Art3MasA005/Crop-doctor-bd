import 'dart:typed_data';

/// Keeps the leaf photos the farmer took, on this phone only.
abstract interface class PhotoStore {
  /// Stores [bytes] (an encoded JPEG or PNG) under [id] and returns a path
  /// the app can show the photo from later.
  Future<String> save(String id, Uint8List bytes);
}
