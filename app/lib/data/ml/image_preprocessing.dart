import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// A photo as the model receives it, plus the photo's own size after EXIF
/// orientation (the overlay needs it to lay a square map back over the
/// photo, which the model saw stretched to a square).
class ModelInput {
  const ModelInput(this.tensor, this.photoWidth, this.photoHeight);

  /// `[1][size][size][3]` of int (uint8 models) or double (float models).
  final Object tensor;
  final int photoWidth;
  final int photoHeight;
}

/// Decode and resize only. Shared by the classifier and the Grad-CAM model so
/// both see exactly the same pixels.
///
/// **The pixel values are NOT normalised, and must never be.** The Keras
/// model was built with `include_preprocessing=True`, so rescaling and
/// normalisation are baked into the graph and the exported model expects raw
/// 0-255 input (see `assets/models/model_metadata.json`, which records
/// `"input_range": "[0, 255]"`). Dividing by 255 here would silently destroy
/// accuracy without throwing -- it is the single most likely integration bug
/// in this project.
ModelInput preprocessPhoto(Uint8List bytes, int size, {required bool quantised}) {
  final raw = img.decodeImage(bytes);
  if (raw == null) throw const FormatException('Undecodable image');

  // Apply the EXIF orientation flag. Android stores most captures rotated
  // with a flag rather than rotating the pixels, so without this the model
  // sees a sideways leaf while the user sees an upright one.
  final decoded = img.bakeOrientation(raw);

  // `average` (box filter), NOT `linear`.
  //
  // Training and evaluation resize with tf.image.resize(antialias=True), and
  // a phone photo is downscaled by more than 10x to reach 224px. Plain
  // bilinear point-samples that reduction and aliases away exactly the
  // fine-grained texture the diseases are distinguished by. Measured on 12
  // held-out field images: mean confidence 0.649 antialiased vs 0.609
  // without, and 6 of the 12 dropped below the 0.60 threshold -- i.e. half
  // of them would reach the user as "not sure" purely from this line.
  final resized = img.copyResize(decoded, width: size, height: size, interpolation: img.Interpolation.average);

  final Object tensor;
  if (quantised) {
    tensor = List.generate(
      1,
      (_) => List.generate(
        size,
        (y) => List.generate(size, (x) {
          final p = resized.getPixel(x, y);
          return <int>[p.r.toInt(), p.g.toInt(), p.b.toInt()];
        }),
      ),
    );
  } else {
    tensor = List.generate(
      1,
      (_) => List.generate(
        size,
        (y) => List.generate(size, (x) {
          final p = resized.getPixel(x, y);
          // Cast to double, do NOT scale.
          return <double>[p.r.toDouble(), p.g.toDouble(), p.b.toDouble()];
        }),
      ),
    );
  }
  return ModelInput(tensor, decoded.width, decoded.height);
}
