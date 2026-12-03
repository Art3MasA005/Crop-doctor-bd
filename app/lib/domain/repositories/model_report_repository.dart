import '../entities/model_report.dart';

/// Source of the model's published evaluation numbers.
abstract interface class ModelReportRepository {
  /// Never throws: an unreadable report is [ModelReport.empty], which the
  /// screens show as "Not measured yet".
  Future<ModelReport> load();
}
