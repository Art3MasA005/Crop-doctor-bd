import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/services.dart';

import '../../domain/entities/attention_map.dart';
import '../../domain/repositories/leaf_explainer.dart';
import 'cam_isolate.dart';

/// The Grad-CAM model behind the result screen's overlay.
///
/// Loaded the first time someone turns the overlay on, not at start-up: most
/// scans never ask, and the model is another 7.8 MB in memory.
class ModelExplainer implements LeafExplainer {
  ModelExplainer._(this._isolate, this._classIndex);

  final CamIsolate _isolate;
  final Map<String, int> _classIndex;

  static const _modelAsset = 'assets/models/model_cam.tflite';
  static const _labelsAsset = 'assets/models/labels.json';
  static const _metadataAsset = 'assets/models/model_metadata.json';

  static Future<ModelExplainer> load() async {
    final metadata = jsonDecode(await rootBundle.loadString(_metadataAsset)) as Map<String, dynamic>;
    final labels = jsonDecode(await rootBundle.loadString(_labelsAsset)) as Map<String, dynamic>;
    final classIndex = {
      for (final c in (labels['classes'] as List).cast<Map<String, dynamic>>()) c['name'] as String: c['index'] as int,
    };
    final isolate = await CamIsolate.spawn(modelAsset: _modelAsset, inputSize: metadata['image_size'] as int);
    return ModelExplainer._(isolate, classIndex);
  }

  @override
  Future<AttentionMap> explain(Uint8List imageBytes, String classId) async {
    final index = _classIndex[classId];
    if (index == null) throw ArgumentError.value(classId, 'classId', 'not in labels.json');
    final result = await _isolate.run(imageBytes, index);
    // FR-11's on-device latency log, alongside the classifier's.
    developer.log('${result.latencyMs} ms', name: 'crop_doctor.gradcam');
    return AttentionMap.fromRaw(
      rows: result.rows,
      columns: result.columns,
      raw: result.values,
      photoWidth: result.photoWidth,
      photoHeight: result.photoHeight,
    );
  }

  @override
  void dispose() => _isolate.dispose();
}
