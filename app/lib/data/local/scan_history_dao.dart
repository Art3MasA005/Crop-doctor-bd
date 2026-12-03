import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/scan_record.dart';
import '../datasources/scan_record_codec.dart';

/// The `scans` table in the on-device SQLite database.
///
/// Each row holds the record as [ScanRecordCodec] JSON rather than a column
/// per field: the codec is already the one versioned definition of a saved
/// scan (enums stored by name, unknown values rejected), and a column-level
/// copy would be a second schema to keep in step with it. `scanned_at` gets
/// its own indexed column because it is the one thing History sorts by.
class ScanHistoryDao {
  ScanHistoryDao._(this._db);

  final Database _db;

  static const _table = 'scans';
  static const _schemaVersion = 1;

  /// Opens (creating on first run) the database at [path]. Tests pass the
  /// FFI [factory] and an in-memory path; the app uses the platform default.
  static Future<ScanHistoryDao> open(String path, {DatabaseFactory? factory}) async {
    final db = await (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(version: _schemaVersion, onCreate: _create),
    );
    return ScanHistoryDao._(db);
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute('CREATE TABLE $_table (id TEXT PRIMARY KEY, scanned_at INTEGER NOT NULL, record TEXT NOT NULL)');
    await db.execute('CREATE INDEX ${_table}_scanned_at ON $_table (scanned_at)');
  }

  /// Saves [records] in one transaction. A record whose id is already stored
  /// replaces it, so re-running an import cannot duplicate scans.
  Future<void> insertAll(Iterable<ScanRecord> records) => _db.transaction((txn) async {
    final batch = txn.batch();
    for (final record in records) {
      batch.insert(_table, _row(record), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  });

  Future<void> insert(ScanRecord record) => insertAll([record]);

  /// Every stored scan, newest first. A row that no longer decodes (written
  /// by a newer build, or damaged) is skipped rather than failing the list.
  Future<List<ScanRecord>> loadNewestFirst() async {
    final rows = await _db.query(_table, columns: ['record'], orderBy: 'scanned_at DESC');
    final records = <ScanRecord>[];
    for (final row in rows) {
      try {
        records.add(ScanRecordCodec.decode(jsonDecode(row['record']! as String) as Map<String, Object?>));
      } on Object catch (error) {
        debugPrint('Skipping unreadable scan row: $error');
      }
    }
    return records;
  }

  Future<void> close() => _db.close();

  static Map<String, Object?> _row(ScanRecord record) => {
    'id': record.id,
    'scanned_at': record.scannedAt.microsecondsSinceEpoch,
    'record': jsonEncode(ScanRecordCodec.encode(record)),
  };
}
