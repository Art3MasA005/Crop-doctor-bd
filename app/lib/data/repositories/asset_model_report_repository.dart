import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/model_report.dart';
import '../../domain/repositories/model_report_repository.dart';
import '../datasources/model_report_codec.dart';

/// Reads the report `make bundle` puts beside the model.
class AssetModelReportRepository implements ModelReportRepository {
  const AssetModelReportRepository(this._bundle);

  final AssetBundle _bundle;

  static const asset = 'assets/models/model_report.json';

  @override
  Future<ModelReport> load() async {
    try {
      final json = jsonDecode(await _bundle.loadString(asset)) as Map<String, dynamic>;
      return ModelReportCodec.decode(json);
    } on Object catch (error) {
      // A missing or stale report must not crash Settings; every number
      // then reads "Not measured yet", which is the truth on this build.
      debugPrint('model_report.json unreadable, showing nothing measured: $error');
      return ModelReport.empty;
    }
  }
}
