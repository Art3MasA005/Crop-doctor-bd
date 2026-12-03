import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/services.dart';

import '../../domain/entities/prediction.dart';
import '../../domain/repositories/disease_classifier.dart';
import 'inference_isolate.dart';

/// The only path between the UI and TFLite.
///
/// Widgets never touch an [Interpreter]; they go through this. That keeps the
/// "do not normalise" rule (see [InferenceIsolate]) in one auditable place.
class ModelRepository implements DiseaseClassifier {
  ModelRepository._(this._isolate, this._labels, this.metadata);

  final InferenceIsolate _isolate;
  final List<DiseaseClass> _labels;
  final ModelMetadata metadata;

  static const _modelAsset = 'assets/models/model.tflite';
  static const _labelsAsset = 'assets/models/labels.json';
  static const _metadataAsset = 'assets/models/model_metadata.json';

  static Future<ModelRepository> load() async {
    final metadata = ModelMetadata.fromJson(
      jsonDecode(await rootBundle.loadString(_metadataAsset)) as Map<String, dynamic>,
    );

    final labelsJson = jsonDecode(await rootBundle.loadString(_labelsAsset)) as Map<String, dynamic>;
    final labels = (labelsJson['classes'] as List).map((e) => DiseaseClass.fromJson(e as Map<String, dynamic>)).toList()
      ..sort((a, b) => a.index.compareTo(b.index));

    final isolate = await InferenceIsolate.spawn(modelAsset: _modelAsset, inputSize: metadata.imageSize);

    return ModelRepository._(isolate, labels, metadata);
  }

  int get numClasses => _labels.length;

  @override
  Future<Prediction> classify(Uint8List imageBytes) async {
    final result = await _isolate.run(imageBytes);

    if (result.scores.length != _labels.length) {
      throw StateError(
        'Model emits ${result.scores.length} classes but labels.json lists '
        '${_labels.length}. The bundled model and labels are out of sync -- '
        'run `make bundle` again.',
      );
    }

    final ranked = <ScoredClass>[
      for (var i = 0; i < result.scores.length; i++) ScoredClass(_labels[i], result.scores[i]),
    ]..sort((a, b) => b.confidence.compareTo(a.confidence));

    // PRD FR-11. The README latency table is desktop-only; this line is how
    // real on-device numbers get collected (`flutter logs`, or DevTools).
    developer.log('${result.latencyMs} ms', name: 'crop_doctor.inference');

    return Prediction(top: ranked.first, topThree: ranked.take(3).toList(), latencyMs: result.latencyMs);
  }

  @override
  void dispose() => _isolate.dispose();
}

/// Mirrors `model_metadata.json`, written by `scripts/export_tflite.py`.
class ModelMetadata {
  const ModelMetadata({required this.imageSize, required this.inputRange, required this.confidenceThreshold});

  final int imageSize;

  /// Recorded as `[0, 255]`. Read it before touching preprocessing.
  final String inputRange;
  final double confidenceThreshold;

  factory ModelMetadata.fromJson(Map<String, dynamic> json) => ModelMetadata(
    imageSize: json['image_size'] as int,
    inputRange: json['input_range'] as String,
    confidenceThreshold: (json['confidence_threshold'] as num).toDouble(),
  );
}
