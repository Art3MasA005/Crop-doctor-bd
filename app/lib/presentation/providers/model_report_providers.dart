import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/model_report.dart';
import '../../domain/entities/prediction.dart';
import '../../domain/repositories/model_report_repository.dart';

/// Overridden in main.dart with the asset-backed repository, and in tests.
final modelReportRepositoryProvider = Provider<ModelReportRepository>(
  (ref) => throw UnimplementedError('Override modelReportRepositoryProvider in main.dart'),
);

/// The bundled evaluation numbers, read once per session.
final modelReportProvider = FutureProvider<ModelReport>((ref) => ref.watch(modelReportRepositoryProvider).load());

/// The newest prediction this session, for Settings -> Model info only (the
/// one screen allowed to show a raw percentage). Held in memory, not saved:
/// History stores what the farmer was told, not the model's raw scores.
final lastPredictionProvider = StateProvider<Prediction?>((ref) => null);
