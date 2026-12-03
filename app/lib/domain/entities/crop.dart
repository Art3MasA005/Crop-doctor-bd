/// The four crops the model was trained on.
///
/// Order is the order the design shows them in (chips, filters, "Works on").
enum Crop {
  rice,
  potato,
  tomato,
  corn;

  /// Parses the `crop` field of a model label. Returns null for the rejection
  /// classes, whose crop is `_none`.
  static Crop? fromLabel(String value) {
    for (final crop in Crop.values) {
      if (crop.name == value) return crop;
    }
    return null;
  }
}
