import 'package:crop_disease_detector/data/ml/inference_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dequantises uint8 scores with the model scale and zero-point', () {
    const q = OutputQuantisation(1 / 256, 0);
    expect(q.dequantise([0, 128, 255]), [0.0, 0.5, 255 / 256]);
  });

  test('a non-zero zero-point is subtracted before scaling', () {
    const q = OutputQuantisation(0.5, 10);
    expect(q.dequantise([10, 12]), [0.0, 1.0]);
  });

}
