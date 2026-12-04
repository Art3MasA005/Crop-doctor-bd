import '../entities/disease_guidance.dart';

/// Sourced guidance for each crop class, bundled with the app.
abstract interface class DiseaseGuidanceRepository {
  /// Never throws: an unknown class, a healthy class, or unreadable content
  /// is [DiseaseGuidance.none], which the screen shows as "Not verified yet".
  Future<DiseaseGuidance> forClass(String classId);
}
