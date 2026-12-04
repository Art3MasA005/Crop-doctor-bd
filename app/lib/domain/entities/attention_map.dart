import 'dart:math' as math;

/// Where the model looked when it named one class: Grad-CAM on the class
/// logit, a coarse grid (7 x 7 for the bundled model) scaled so its hottest
/// cell is 1.
///
/// The grid covers the whole photo as the model saw it -- stretched to a
/// square -- so drawing it back needs the photo's own size.
class AttentionMap {
  const AttentionMap._({
    required this.rows,
    required this.columns,
    required this.values,
    required this.photoWidth,
    required this.photoHeight,
  });

  /// [raw] is the model's map, row-major and already ReLU'd. Each map is
  /// scaled by its own maximum: Grad-CAM magnitudes mean nothing across
  /// photos, only the shape within one does.
  factory AttentionMap.fromRaw({
    required int rows,
    required int columns,
    required List<double> raw,
    required int photoWidth,
    required int photoHeight,
  }) {
    if (raw.length != rows * columns) {
      throw ArgumentError('A $rows x $columns map needs ${rows * columns} values, got ${raw.length}.');
    }
    final peak = raw.fold<double>(0, math.max);
    return AttentionMap._(
      rows: rows,
      columns: columns,
      values: List.unmodifiable([for (final v in raw) peak > 0 ? math.max(v, 0) / peak : 0.0]),
      photoWidth: photoWidth,
      photoHeight: photoHeight,
    );
  }

  final int rows;
  final int columns;

  /// Row-major, 0..1.
  final List<double> values;
  final int photoWidth;
  final int photoHeight;

  /// No cell supports the class at all. Rare, but then there is nothing
  /// honest to draw.
  bool get isFlat => values.every((v) => v == 0);

  double at(int row, int column) => values[row * columns + column];

  /// Bilinear between cell centres, [u] and [v] in 0..1 across the photo.
  /// Clamped at the edges, like an upsampled heatmap.
  double sample(double u, double v) {
    final x = (u * columns - 0.5).clamp(0.0, columns - 1.0);
    final y = (v * rows - 0.5).clamp(0.0, rows - 1.0);
    final x0 = x.floor(), y0 = y.floor();
    final x1 = math.min(x0 + 1, columns - 1), y1 = math.min(y0 + 1, rows - 1);
    final fx = x - x0, fy = y - y0;
    final top = at(y0, x0) * (1 - fx) + at(y0, x1) * fx;
    final bottom = at(y1, x0) * (1 - fx) + at(y1, x1) * fx;
    return top * (1 - fy) + bottom * fy;
  }
}
