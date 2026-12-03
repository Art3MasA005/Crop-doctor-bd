import '../entities/scan_record.dart';
import '../repositories/scan_history_repository.dart';

/// Every saved scan, newest first, as Home and History show them.
class LoadScanHistory {
  const LoadScanHistory(this._repository);

  final ScanHistoryRepository _repository;

  Future<List<ScanRecord>> call() async {
    final records = await _repository.loadAll();
    return [...records]..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
  }
}
