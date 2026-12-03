import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/model_report.dart';
import 'package:crop_disease_detector/domain/repositories/model_report_repository.dart';
import 'package:crop_disease_detector/presentation/providers/model_report_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FakeModelReportRepository implements ModelReportRepository {
  const FakeModelReportRepository(this.report);

  final ModelReport report;

  @override
  Future<ModelReport> load() async => report;
}

Override modelReportOverride(ModelReport report) =>
    modelReportRepositoryProvider.overrideWithValue(FakeModelReportRepository(report));

/// Shaped like the shipped model's report: field numbers well below lab,
/// no lab rice, and the unsupported-crop rate measured on lab photos only.
const sampleModelReport = ModelReport(
  variant: 'int8',
  inputSize: 224,
  fieldAccuracy: Measurement(rate: 0.8267, sampleCount: 1189, split: EvalSplit.testField),
  labAccuracy: Measurement(rate: 0.9393, sampleCount: 1515, split: EvalSplit.testLab),
  labFieldGap: 0.1125,
  fieldAccuracyByCrop: {
    Crop.rice: Measurement(rate: 0.9403, sampleCount: 452, split: EvalSplit.testField),
    Crop.potato: Measurement(rate: 0.5323, sampleCount: 62, split: EvalSplit.testField),
    Crop.tomato: Measurement(rate: 0.4537, sampleCount: 205, split: EvalSplit.testField),
  },
  notALeafRecall: Measurement(rate: 0.9917, sampleCount: 360, split: EvalSplit.testField),
  unsupportedCropRecall: Measurement(rate: 0.9917, sampleCount: 120, split: EvalSplit.testLab),
);
