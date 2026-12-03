import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/scan_record.dart';
import '../datasources/scan_record_codec.dart';
import 'scan_history_dao.dart';

/// Moves scans saved by builds before the database (one JSON list in shared
/// preferences) into [dao], once, so updating the app does not empty History.
///
/// The old key is removed only after the database write commits; if the app
/// dies in between, the next start imports again and the id primary key keeps
/// that from duplicating anything. Unreadable entries are dropped, as the old
/// repository already skipped them.
Future<void> importPrefsScans(SharedPreferences prefs, ScanHistoryDao dao) async {
  const legacyKey = 'scans.v1';
  final raw = prefs.getStringList(legacyKey);
  if (raw == null) return;

  final records = <ScanRecord>[];
  for (final entry in raw) {
    try {
      records.add(ScanRecordCodec.decode(jsonDecode(entry) as Map<String, Object?>));
    } on Object catch (error) {
      debugPrint('Not importing unreadable scan record: $error');
    }
  }
  await dao.insertAll(records);
  await prefs.remove(legacyKey);
}
