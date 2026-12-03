import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/prediction.dart';
import '../../domain/repositories/disease_classifier.dart';
import '../../domain/usecases/check_leaf.dart';
import '../device/leaf_camera.dart';
import 'dependencies.dart';
import 'model_report_providers.dart';

/// Device seams for the camera screen, overridden in main.dart and in tests.
final leafCameraFactoryProvider = Provider<LeafCamera Function()>(
  (ref) => throw UnimplementedError('Override leafCameraFactoryProvider in main.dart'),
);

final galleryPickerProvider = Provider<GalleryPicker>(
  (ref) => throw UnimplementedError('Override galleryPickerProvider in main.dart'),
);

final cameraPermissionHelpProvider = Provider<CameraPermissionHelp>(
  (ref) => throw UnimplementedError('Override cameraPermissionHelpProvider in main.dart'),
);

/// The loaded model, kept for the rest of the session once it starts. An
/// error here is "Model could not start"; invalidating retries the load.
final classifierProvider = FutureProvider<DiseaseClassifier>((ref) async {
  final classifier = await ref.watch(classifierLoaderProvider)();
  ref.onDispose(classifier.dispose);
  return classifier;
});

/// Checking a photo needs the model loaded, so this waits for it. Each
/// prediction is also kept for Settings -> Model info.
final checkLeafProvider = FutureProvider<CheckLeaf>(
  (ref) async => CheckLeaf(
    classifier: _RecordingClassifier(
      await ref.watch(classifierProvider.future),
      (prediction) => ref.read(lastPredictionProvider.notifier).state = prediction,
    ),
    photos: ref.watch(photoStoreProvider),
    history: ref.watch(scanHistoryRepositoryProvider),
  ),
);

/// Passes predictions through unchanged, noting the latest one.
class _RecordingClassifier implements DiseaseClassifier {
  const _RecordingClassifier(this._inner, this._record);

  final DiseaseClassifier _inner;
  final void Function(Prediction) _record;

  @override
  Future<Prediction> classify(Uint8List imageBytes) async {
    final prediction = await _inner.classify(imageBytes);
    _record(prediction);
    return prediction;
  }

  /// The inner classifier belongs to [classifierProvider], which disposes it.
  @override
  void dispose() {}
}
