import 'dart:typed_data';

import '../entities/scan_record.dart';
import '../repositories/disease_classifier.dart';
import '../repositories/photo_store.dart';
import '../repositories/scan_history_repository.dart';
import 'prediction_interpreter.dart';

/// Checks one leaf photo: runs the model, decides what may be said about it,
/// and saves the photo and the result to History.
///
/// Every scan is saved, refusals included: History shows a refused scan by
/// its refusal title, never by a disease name.
class CheckLeaf {
  const CheckLeaf({required this.classifier, required this.photos, required this.history, this.clock = DateTime.now});

  final DiseaseClassifier classifier;
  final PhotoStore photos;
  final ScanHistoryRepository history;
  final DateTime Function() clock;

  /// Throws if the model cannot run; nothing is saved in that case.
  Future<ScanRecord> call(Uint8List imageBytes) async {
    final prediction = await classifier.classify(imageBytes);
    final interpretation = PredictionInterpreter.interpret(prediction);
    final scannedAt = clock();
    final id = scannedAt.microsecondsSinceEpoch.toString();
    final path = await photos.save(id, imageBytes);
    final record = ScanRecord(
      id: id,
      scannedAt: scannedAt,
      outcome: interpretation.outcome,
      image: PhotoScanImage(path),
      alternatives: interpretation.alternatives,
    );
    await history.save(record);
    return record;
  }
}
