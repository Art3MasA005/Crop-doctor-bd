import '../../domain/entities/scan_record.dart';
import '../../domain/repositories/scan_history_repository.dart';
import '../local/scan_history_dao.dart';

/// Scans saved on this phone, in the SQLite `scans` table.
///
/// The photos themselves live in files (see FilePhotoStore); the table holds
/// only their paths, so it stays small.
class LocalScanHistoryRepository implements ScanHistoryRepository {
  const LocalScanHistoryRepository(this._dao, {this.seed = const []});

  final ScanHistoryDao _dao;

  /// Development sample data, listed after the real scans; empty in every
  /// normal run.
  final List<ScanRecord> seed;

  @override
  Future<List<ScanRecord>> loadAll() async => List.unmodifiable([...await _dao.loadNewestFirst(), ...seed]);

  @override
  Future<void> save(ScanRecord record) => _dao.insert(record);
}
