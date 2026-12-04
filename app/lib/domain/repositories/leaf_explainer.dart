import 'dart:typed_data';

import '../entities/attention_map.dart';

/// Shows where the model looked for a class. Implemented by a second
/// on-device TFLite model with Grad-CAM baked in; widgets never see it.
abstract interface class LeafExplainer {
  /// [imageBytes] is the encoded photo exactly as it was classified;
  /// [classId] is the class on screen, which after "Show anyway" is not
  /// always the model's first choice.
  Future<AttentionMap> explain(Uint8List imageBytes, String classId);

  void dispose();
}
