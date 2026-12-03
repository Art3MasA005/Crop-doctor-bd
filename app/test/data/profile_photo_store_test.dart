import 'dart:io';
import 'dart:typed_data';

import 'package:crop_disease_detector/data/storage/file_profile_photo_store.dart';
import 'package:crop_disease_detector/domain/repositories/profile_photo_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// A landscape picture: left third red, middle third green, right third blue.
Uint8List _stripes({int width = 900, int height = 300}) {
  final image = img.Image(width: width, height: height);
  for (final p in image) {
    final third = p.x * 3 ~/ width;
    p
      ..r = third == 0 ? 255 : 0
      ..g = third == 1 ? 255 : 0
      ..b = third == 2 ? 255 : 0;
  }
  return img.encodePng(image);
}

void main() {
  test('crops the centre square and makes it 320 x 320 JPEG', () {
    final (jpeg, rejection) = squareProfileJpeg(_stripes());
    expect(rejection, isNull);
    final out = img.decodeJpg(jpeg!)!;
    expect((out.width, out.height), (profilePhotoSide, profilePhotoSide));
    // The centre square of the stripes is the green third only.
    final centre = out.getPixel(160, 160);
    expect(centre.g, greaterThan(200));
    expect(centre.r, lessThan(60));
    final edge = out.getPixel(5, 160);
    expect(edge.g, greaterThan(200), reason: 'red must have been cropped away');
  });

  test('bytes that are not a picture are "not an image"', () {
    final (jpeg, rejection) = squareProfileJpeg(Uint8List.fromList('hello, not a picture'.codeUnits));
    expect((jpeg, rejection), (null, PhotoRejection.notAnImage));
  });

  test('a picture cut short is "unreadable"', () {
    final png = _stripes();
    final (jpeg, rejection) = squareProfileJpeg(Uint8List.sublistView(png, 0, 60));
    expect((jpeg, rejection), (null, PhotoRejection.unreadable));
  });

  test('saves under a new name each time and deletes cleanly', () async {
    final root = await Directory.systemTemp.createTemp('profile_photo_test');
    addTearDown(() => root.delete(recursive: true));
    final store = FileProfilePhotoStore(root: () async => root);

    final first = await store.saveSquare(_stripes());
    final second = await store.saveSquare(_stripes());
    expect(first, isNot(second), reason: 'Image.file caches by path');
    expect(File(first).existsSync(), isTrue);

    await store.delete(first);
    await store.delete(first);
    expect(File(first).existsSync(), isFalse);
    await expectLater(store.saveSquare(Uint8List(8)), throwsA(isA<ProfilePhotoRejected>()));
  });
}
