import 'package:crop_disease_detector/data/ml/cam_isolate.dart';
import 'package:crop_disease_detector/data/ml/image_preprocessing.dart';
import 'package:crop_disease_detector/data/ml/inference_isolate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  // [1][2][2][3]: cell (r, c) holds class k at value 100*r + 10*c + k.
  final output = [
    [
      for (var r = 0; r < 2; r++)
        [
          for (var c = 0; c < 2; c++) [for (var k = 0; k < 3; k++) 100 * r + 10 * c + k],
        ],
    ],
  ];

  test('takes one class channel, row-major', () {
    expect(camChannel(output, 2, const OutputQuantisation(1, 0)), [2, 12, 102, 112]);
  });

  test('dequantises with the map tensor scale and zero-point', () {
    expect(camChannel(output, 0, const OutputQuantisation(0.5, 10)), [-5, 0, 45, 50]);
  });

  test('reads a float model output as is', () {
    final float = [
      [
        [
          [0.5, 1.5],
        ],
      ],
    ];
    expect(camChannel(float, 1, null), [1.5]);
  });

  group('preprocessPhoto', () {
    // A wide, flat-coloured photo: a box filter keeps the colour exactly.
    final photo = img.encodePng(img.Image(width: 40, height: 20)..clear(img.ColorRgb8(200, 100, 50)));

    test('feeds raw 0-255 pixels: never normalised', () {
      final input = preprocessPhoto(photo, 8, quantised: true);
      final pixels = (input.tensor as List).first as List;
      expect(pixels.length, 8);
      expect((pixels.first as List).first, [200, 100, 50]);

      final asFloat = preprocessPhoto(photo, 8, quantised: false);
      final first = (((asFloat.tensor as List).first as List).first as List).first;
      expect(first, [200.0, 100.0, 50.0]);
    });

    test("reports the photo's own size, which the overlay maps the square back onto", () {
      final input = preprocessPhoto(photo, 8, quantised: true);
      expect((input.photoWidth, input.photoHeight), (40, 20));
    });
  });
}
