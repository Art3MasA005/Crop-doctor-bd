import '../entities/scan_record.dart';

/// Profile's three counts. A refusal is a scan but neither a disease nor
/// healthy: the app did not name anything, so it must not be counted as either.
class ScanTally {
  const ScanTally({required this.scans, required this.diseases, required this.healthy});

  factory ScanTally.of(Iterable<ScanRecord> records) {
    var scans = 0, diseases = 0, healthy = 0;
    for (final record in records) {
      scans++;
      if (record.outcome case Diagnosis(:final isHealthy)) {
        isHealthy ? healthy++ : diseases++;
      }
    }
    return ScanTally(scans: scans, diseases: diseases, healthy: healthy);
  }

  final int scans;

  /// Scans whose result named a disease (not distinct diseases).
  final int diseases;
  final int healthy;
}
