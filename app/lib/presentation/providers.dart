import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ml/model_repository.dart';
import '../domain/entities/prediction.dart';

/// Loads the interpreter once and keeps it alive for the app's lifetime.
/// Spawning the isolate per scan would add ~300ms to every capture.
final modelRepositoryProvider = FutureProvider<ModelRepository>((ref) async {
  final repo = await ModelRepository.load();
  ref.onDispose(repo.dispose);
  return repo;
});

/// The most recent scan. Null until the user captures something.
final predictionProvider =
    StateNotifierProvider<PredictionNotifier, AsyncValue<Prediction?>>(
  (ref) => PredictionNotifier(ref),
);

class PredictionNotifier extends StateNotifier<AsyncValue<Prediction?>> {
  PredictionNotifier(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<void> classify(Uint8List imageBytes) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = await _ref.read(modelRepositoryProvider.future);
      return repo.classify(imageBytes);
    });
  }

  void clear() => state = const AsyncValue.data(null);
}
