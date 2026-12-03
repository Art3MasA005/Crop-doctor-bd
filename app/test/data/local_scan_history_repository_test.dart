import 'dart:convert';
import 'dart:io';

import 'package:crop_disease_detector/data/datasources/scan_record_codec.dart';
import 'package:crop_disease_detector/data/local/prefs_scan_import.dart';
import 'package:crop_disease_detector/data/local/scan_history_dao.dart';
import 'package:crop_disease_detector/data/repositories/local_scan_history_repository.dart';
import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final _older = ScanRecord(
  id: '1',
  scannedAt: DateTime(2026, 11, 30, 9),
  outcome: const Refusal(
    RefusalReason.notSure,
    bestGuess: Diagnosis(classId: 'rice___brown_spot', crop: Crop.rice, certainty: Certainty.notSure),
  ),
  image: const PhotoScanImage('/scans/1.jpg'),
  alternatives: const ['rice___healthy'],
);

final _newer = ScanRecord(
  id: '2',
  scannedAt: DateTime(2026, 12, 2, 8),
  outcome: const Diagnosis(classId: 'potato___late_blight', crop: Crop.potato, certainty: Certainty.likely),
  image: const PhotoScanImage('/scans/2.jpg'),
);

void main() {
  sqfliteFfiInit();
  late Directory dir;
  late String dbPath;
  final opened = <ScanHistoryDao>[];

  Future<ScanHistoryDao> openDao() async {
    final dao = await ScanHistoryDao.open(dbPath, factory: databaseFactoryFfi);
    opened.add(dao);
    return dao;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('scan_history_test');
    dbPath = p.join(dir.path, 'scans.db');
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    for (final dao in opened) {
      await dao.close();
    }
    opened.clear();
    await dir.delete(recursive: true);
  });

  test('saved scans survive reopening the database, newest first, every field intact', () async {
    final first = await openDao();
    await LocalScanHistoryRepository(first).save(_older);
    await LocalScanHistoryRepository(first).save(_newer);
    await first.close();
    opened.remove(first);

    final loaded = await LocalScanHistoryRepository(await openDao()).loadAll();
    expect(loaded.map((r) => r.id), ['2', '1']);
    final refusal = loaded[1].outcome as Refusal;
    expect(refusal.reason, RefusalReason.notSure);
    expect(refusal.bestGuess?.classId, 'rice___brown_spot');
    expect(loaded[1].alternatives, ['rice___healthy']);
    expect(loaded[1].scannedAt, _older.scannedAt);
    expect((loaded[0].outcome as Diagnosis).certainty, Certainty.likely);
    expect((loaded[0].image as PhotoScanImage).path, '/scans/2.jpg');
  });

  test('saving the same id twice keeps one scan', () async {
    final repository = LocalScanHistoryRepository(await openDao());
    await repository.save(_older);
    await repository.save(_older);
    expect(await repository.loadAll(), hasLength(1));
  });

  test('an unreadable row is skipped, not fatal', () async {
    final dao = await openDao();
    await dao.insert(_newer);
    // A second connection: the default single instance would be the DAO's
    // own, and closing it would close the DAO too.
    final raw = await databaseFactoryFfi.openDatabase(dbPath, options: OpenDatabaseOptions(singleInstance: false));
    await raw.insert('scans', {'id': 'x', 'scanned_at': 0, 'record': '{"id":"x"}'});
    await raw.insert('scans', {'id': 'y', 'scanned_at': 1, 'record': 'not json'});
    await raw.close();

    expect((await dao.loadNewestFirst()).map((r) => r.id), ['2']);
  });

  test('development seed scans list after the real ones', () async {
    final repository = LocalScanHistoryRepository(await openDao(), seed: [_older]);
    await repository.save(_newer);
    expect((await repository.loadAll()).map((r) => r.id), ['2', '1']);
  });

  group('importing scans saved before the database', () {
    String legacy(ScanRecord r) => jsonEncode(ScanRecordCodec.encode(r));

    test('moves every readable scan in and clears the old key', () async {
      SharedPreferences.setMockInitialValues({
        'scans.v1': [legacy(_newer), 'not json', legacy(_older)],
      });
      final prefs = await SharedPreferences.getInstance();
      final dao = await openDao();

      await importPrefsScans(prefs, dao);

      expect((await dao.loadNewestFirst()).map((r) => r.id), ['2', '1']);
      expect(prefs.getStringList('scans.v1'), isNull);
    });

    test('running it again after an interrupted import duplicates nothing', () async {
      SharedPreferences.setMockInitialValues({
        'scans.v1': [legacy(_older)],
      });
      final prefs = await SharedPreferences.getInstance();
      final dao = await openDao();
      await dao.insert(_older); // the database write landed, the key removal did not

      await importPrefsScans(prefs, dao);

      expect(await dao.loadNewestFirst(), hasLength(1));
    });

    test('does nothing when there is no old list', () async {
      final prefs = await SharedPreferences.getInstance();
      final dao = await openDao();
      await importPrefsScans(prefs, dao);
      expect(await dao.loadNewestFirst(), isEmpty);
    });
  });
}
