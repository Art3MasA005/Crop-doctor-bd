import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../domain/repositories/profile_photo_store.dart';

/// Writes the profile photo to the app's private documents folder.
class FileProfilePhotoStore implements ProfilePhotoStore {
  const FileProfilePhotoStore({Future<Directory> Function()? root}) : _root = root ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _root;

  @override
  Future<String> saveSquare(Uint8List picked) async {
    // Decoding a phone photo takes long enough to drop frames on the UI.
    final (jpeg, rejection) = await Isolate.run(() => squareProfileJpeg(picked));
    if (rejection != null) throw ProfilePhotoRejected(rejection);

    final folder = await Directory('${(await _root()).path}${Platform.pathSeparator}profile').create(recursive: true);
    // A new name each time: Image.file caches by path, so reusing one name
    // would keep showing the old photo.
    final name = 'photo_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final file = File('${folder.path}${Platform.pathSeparator}$name');
    await file.writeAsBytes(jpeg!, flush: true);
    return file.path;
  }

  @override
  Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}

/// Handoff, Profile → Photo: centre-crop to a square, resize to 320 x 320,
/// JPEG quality .86.
const profilePhotoSide = 320;
const profilePhotoQuality = 86;

/// Pure and synchronous so it can run in an isolate and be tested directly.
/// Returns the JPEG, or why the input was refused.
(Uint8List?, PhotoRejection?) squareProfileJpeg(Uint8List bytes) {
  final decoder = img.findDecoderForData(bytes);
  if (decoder == null) return (null, PhotoRejection.notAnImage);
  final decoded = decoder.decode(bytes);
  if (decoded == null) return (null, PhotoRejection.unreadable);

  // Phones store portrait shots sideways plus an EXIF turn; apply it first
  // so the crop is taken from the picture the farmer saw.
  final upright = img.bakeOrientation(decoded);
  final side = upright.width < upright.height ? upright.width : upright.height;
  final square = img.copyCrop(
    upright,
    x: (upright.width - side) ~/ 2,
    y: (upright.height - side) ~/ 2,
    width: side,
    height: side,
  );
  final resized = img.copyResize(
    square,
    width: profilePhotoSide,
    height: profilePhotoSide,
    interpolation: img.Interpolation.average,
  );
  return (img.encodeJpg(resized, quality: profilePhotoQuality), null);
}
