import '../entities/scan_record.dart';

/// Scans saved on this phone.
abstract interface class ScanHistoryRepository {
  /// Every saved scan, newest first.
  Future<List<ScanRecord>> loadAll();

  /// Adds [record] as the newest scan.
  Future<void> save(ScanRecord record);
}
