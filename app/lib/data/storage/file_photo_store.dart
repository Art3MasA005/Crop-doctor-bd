import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../domain/repositories/photo_store.dart';

/// Writes scan photos to the app's private documents folder. Nothing leaves
/// the phone.
class FilePhotoStore implements PhotoStore {
  const FilePhotoStore();

  @override
  Future<String> save(String id, Uint8List bytes) async {
    final root = await getApplicationDocumentsDirectory();
    final folder = await Directory('${root.path}${Platform.pathSeparator}scans').create(recursive: true);
    final file = File('${folder.path}${Platform.pathSeparator}$id.jpg');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}
