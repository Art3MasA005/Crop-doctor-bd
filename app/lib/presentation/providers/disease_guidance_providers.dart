import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/disease_guidance.dart';
import '../../domain/repositories/disease_guidance_repository.dart';

/// Overridden in main.dart with the asset-backed repository, and in tests.
final diseaseGuidanceRepositoryProvider = Provider<DiseaseGuidanceRepository>(
  (ref) => throw UnimplementedError('Override diseaseGuidanceRepositoryProvider in main.dart'),
);

/// Sourced guidance for one class id.
final diseaseGuidanceProvider = FutureProvider.family<DiseaseGuidance, String>(
  (ref, classId) => ref.watch(diseaseGuidanceRepositoryProvider).forClass(classId),
);
