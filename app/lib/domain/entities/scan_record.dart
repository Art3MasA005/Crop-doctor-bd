import 'certainty.dart';
import 'crop.dart';

/// One saved scan, as shown on Home and in History.
class ScanRecord {
  const ScanRecord({
    required this.id,
    required this.scannedAt,
    required this.outcome,
    required this.image,
    this.alternatives = const [],
  });

  final String id;
  final DateTime scannedAt;
  final ScanOutcome outcome;
  final ScanImage image;

  /// Other crop classes the model ranked next, best first (model label
  /// names). Shown under "Other possibilities", each as "Not sure": the app
  /// never ranks them with numbers.
  final List<String> alternatives;

  /// Crop the record belongs to, for the History filter. Refusals have none.
  Crop? get crop => switch (outcome) {
    Diagnosis(:final crop) => crop,
    Refusal() => null,
  };

  /// A refused scan always shows one segment ("Not sure"), never a diagnosis.
  Certainty get certainty => switch (outcome) {
    Diagnosis(:final certainty) => certainty,
    Refusal() => Certainty.notSure,
  };
}

/// What the app concluded about a scan.
sealed class ScanOutcome {
  const ScanOutcome();
}

/// The model named a class with enough confidence to show it.
final class Diagnosis extends ScanOutcome {
  const Diagnosis({required this.classId, required this.crop, required this.certainty});

  /// Model label name, e.g. `potato___late_blight`.
  final String classId;
  final Crop crop;
  final Certainty certainty;

  /// Healthy classes are named `<crop>___healthy`.
  bool get isHealthy => classId.endsWith('___healthy');
}

/// The app declined to name a disease. The three reasons stay distinct: they
/// have different titles, bodies and actions, and merging them would lose the difference.
final class Refusal extends ScanOutcome {
  const Refusal(this.reason, {this.bestGuess});
  final RefusalReason reason;

  /// For [RefusalReason.notSure] only: the crop class the model leaned
  /// towards, which "Show anyway" reveals with a one-segment band and the
  /// note that the app is not sure. Null when the top answer was itself a
  /// rejection class, so there is nothing to show.
  final Diagnosis? bestGuess;
}

enum RefusalReason {
  /// Top confidence below the threshold.
  notSure,

  /// The model's `not_a_leaf` class.
  notALeaf,

  /// The model's `other_plant` class.
  unsupportedCrop,
}

/// Where the picture for a record comes from.
sealed class ScanImage {
  const ScanImage();
}

/// The photo the user took, stored on the device.
final class PhotoScanImage extends ScanImage {
  const PhotoScanImage(this.path);
  final String path;
}

/// A bundled illustration. Only the development sample data uses this.
final class IllustrationScanImage extends ScanImage {
  const IllustrationScanImage(this.assetPath);
  final String assetPath;
}
