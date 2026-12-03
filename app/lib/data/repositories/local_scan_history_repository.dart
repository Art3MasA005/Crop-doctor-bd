import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/scan_record.dart';
import '../../domain/repositories/scan_history_repository.dart';
import '../datasources/scan_record_codec.dart';

/// Scans saved on this phone, as one JSON list in shared preferences.
///
/// The photos themselves live in files (see FilePhotoStore); this list holds
/// only their paths, so it stays small.
class LocalScanHistoryRepository implements ScanHistoryRepository {
  const LocalScanHistoryRepository(this._prefs, {this.seed = const []});

  final SharedPreferences _prefs;

  /// Development sample data, listed after the real scans; empty in every
  /// normal run.
  final List<ScanRecord> seed;

  static const _key = 'scans.v1';

  @override
  Future<List<ScanRecord>> loadAll() async {
    final saved = _readSaved()..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return List.unmodifiable([...saved, ...seed]);
  }

  @override
  Future<void> save(ScanRecord record) async {
    final raw = _prefs.getStringList(_key) ?? const [];
    await _prefs.setStringList(_key, [jsonEncode(ScanRecordCodec.encode(record)), ...raw]);
  }

  /// A record that no longer decodes (written by a newer build, or damaged)
  /// is skipped rather than failing the whole list.
  List<ScanRecord> _readSaved() {
    final records = <ScanRecord>[];
    for (final entry in _prefs.getStringList(_key) ?? const <String>[]) {
      try {
        records.add(ScanRecordCodec.decode(jsonDecode(entry) as Map<String, Object?>));
      } on Object catch (error) {
        debugPrint('Skipping unreadable scan record: $error');
      }
    }
    return records;
  }
}
