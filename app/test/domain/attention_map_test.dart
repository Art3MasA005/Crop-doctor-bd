import 'package:crop_disease_detector/domain/entities/attention_map.dart';
import 'package:flutter_test/flutter_test.dart';

AttentionMap map(List<double> raw, {int rows = 2, int columns = 2}) =>
    AttentionMap.fromRaw(rows: rows, columns: columns, raw: raw, photoWidth: 4, photoHeight: 3);

void main() {
  test('scales each map by its own peak, so the hottest cell is 1', () {
    expect(map([0, 2, 4, 8]).values, [0, 0.25, 0.5, 1]);
  });

  test('an all-zero map is flat, not a division by zero', () {
    final m = map([0, 0, 0, 0]);
    expect(m.isFlat, isTrue);
    expect(m.values, everyElement(0));
  });

  test('refuses a grid whose size does not match its values', () {
    expect(() => map([1, 2, 3]), throwsArgumentError);
  });

  test('sampling at a cell centre returns that cell; between centres it blends', () {
    final m = map([0, 4, 0, 4]);
    expect(m.sample(0.25, 0.25), 0);
    expect(m.sample(0.75, 0.75), 1);
    expect(m.sample(0.5, 0.5), closeTo(0.5, 1e-9));
    // Clamped beyond the outer centres, not extrapolated.
    expect(m.sample(0, 0), 0);
    expect(m.sample(1, 1), 1);
  });

  test('row-major: rows run top to bottom', () {
    final m = map([0, 0, 0, 4, 0, 0], rows: 2, columns: 3);
    expect(m.at(1, 0), 1);
    expect(m.sample(1 / 6, 0.75), 1);
  });
}
