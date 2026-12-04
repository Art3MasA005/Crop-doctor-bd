import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/disease_guidance.dart';
import '../../domain/repositories/disease_guidance_repository.dart';
import '../datasources/disease_guidance_codec.dart';

/// Reads the bundled guidance once and answers every class from memory.
class AssetDiseaseGuidanceRepository implements DiseaseGuidanceRepository {
  AssetDiseaseGuidanceRepository(this._bundle);

  final AssetBundle _bundle;
  late final Future<Map<String, DiseaseGuidance>> _all = _load();

  static const asset = 'assets/content/diseases_bn.json';

  @override
  Future<DiseaseGuidance> forClass(String classId) async => (await _all)[classId] ?? DiseaseGuidance.none;

  Future<Map<String, DiseaseGuidance>> _load() async {
    try {
      return DiseaseGuidanceCodec.decode(jsonDecode(await _bundle.loadString(asset)) as Map<String, dynamic>);
    } on Object catch (error) {
      // Unreadable content must not crash the detail screen; every section
      // then says "Not verified yet", which is true of this build.
      debugPrint('diseases_bn.json unreadable, showing no guidance: $error');
      return const {};
    }
  }
}
