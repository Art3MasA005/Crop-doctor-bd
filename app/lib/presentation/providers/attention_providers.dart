import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/attention_map.dart';
import '../../domain/repositories/leaf_explainer.dart';
import 'dependencies.dart';

/// The Grad-CAM model, loaded on first use and kept for the session.
final explainerProvider = FutureProvider<LeafExplainer>((ref) async {
  final load = ref.watch(explainerLoaderProvider);
  if (load == null) throw StateError('No Grad-CAM model in this build');
  final explainer = await load();
  ref.onDispose(explainer.dispose);
  return explainer;
});

/// Which photo, and which class on it, to explain.
///
/// Equal by scan and class only: the bytes or path are how to reach the
/// photo, not part of its identity.
class AttentionRequest {
  const AttentionRequest({required this.scanId, required this.classId, this.bytes, this.photoPath})
    : assert(bytes != null || photoPath != null);

  final String scanId;
  final String classId;

  /// The just-taken photo, already in memory.
  final Uint8List? bytes;

  /// A saved scan's photo, as written by the photo store.
  final String? photoPath;

  @override
  bool operator ==(Object other) =>
      other is AttentionRequest && other.scanId == scanId && other.classId == classId;

  @override
  int get hashCode => Object.hash(scanId, classId);
}

/// The map for one scan and class. Computed only once the overlay is turned
/// on, and dropped when the result screen goes away.
final attentionMapProvider = FutureProvider.autoDispose.family<AttentionMap, AttentionRequest>((ref, request) async {
  final explainer = await ref.watch(explainerProvider.future);
  final bytes = request.bytes ?? await File(request.photoPath!).readAsBytes();
  return explainer.explain(bytes, request.classId);
});
