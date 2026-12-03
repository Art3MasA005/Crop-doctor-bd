import 'package:crop_disease_detector/data/repositories/local_scan_history_repository.dart';
import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('saved scans come back newest first, every field intact', () async {
    final repository = LocalScanHistoryRepository(prefs);
    final older = ScanRecord(
      id: '1',
      scannedAt: DateTime(2026, 11, 30, 9),
      outcome: const Refusal(
        RefusalReason.notSure,
        bestGuess: Diagnosis(classId: 'rice___brown_spot', crop: Crop.rice, certainty: Certainty.notSure),
      ),
      image: const PhotoScanImage('/scans/1.jpg'),
      alternatives: const ['rice___healthy'],
    );
    final newer = ScanRecord(
      id: '2',
      scannedAt: DateTime(2026, 12, 2, 8),
      outcome: const Diagnosis(classId: 'potato___late_blight', crop: Crop.potato, certainty: Certainty.likely),
      image: const PhotoScanImage('/scans/2.jpg'),
    );
    await repository.save(older);
    await repository.save(newer);

    final loaded = await LocalScanHistoryRepository(prefs).loadAll();
    expect(loaded.map((r) => r.id), ['2', '1']);
    final refusal = loaded[1].outcome as Refusal;
    expect(refusal.reason, RefusalReason.notSure);
    expect(refusal.bestGuess?.classId, 'rice___brown_spot');
    expect(loaded[1].alternatives, ['rice___healthy']);
    expect((loaded[0].outcome as Diagnosis).certainty, Certainty.likely);
    expect((loaded[0].image as PhotoScanImage).path, '/scans/2.jpg');
  });

  test('an unreadable record is skipped, not fatal', () async {
    await prefs.setStringList('scans.v1', ['{"id":"x"}', 'not json']);
    expect(await LocalScanHistoryRepository(prefs).loadAll(), isEmpty);
  });
}
