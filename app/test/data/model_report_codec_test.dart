import 'dart:convert';
import 'dart:io';

import 'package:crop_disease_detector/data/datasources/model_report_codec.dart';
import 'package:crop_disease_detector/data/repositories/asset_model_report_repository.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/model_report.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _MissingBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => throw Exception('missing $key');
}

void main() {
  group('the bundled report', () {
    late ModelReport report;

    setUpAll(() {
      final json = jsonDecode(File('assets/models/model_report.json').readAsStringSync()) as Map<String, dynamic>;
      report = ModelReportCodec.decode(json);
    });

    test('carries each accuracy under the split it was measured on', () {
      expect(report.fieldAccuracy!.split, EvalSplit.testField);
      expect(report.labAccuracy!.split, EvalSplit.testLab);
      expect(report.fieldAccuracyByCrop.values.map((m) => m.split), everyElement(EvalSplit.testField));
    });

    test('field accuracy is below lab accuracy, and the gap joins them', () {
      final field = report.fieldAccuracy!.rate;
      final lab = report.labAccuracy!.rate;
      expect(field, lessThan(lab));
      expect(report.labFieldGap, closeTo(lab - field, 1e-9));
    });

    test('keeps the two rejection classes apart, each with its own split', () {
      expect(report.notALeafRecall!.split, EvalSplit.testField);
      // No field photos of unsupported crops exist yet (model card).
      expect(report.unsupportedCropRecall!.split, EvalSplit.testLab);
    });

    test('lists all four crops measured in the field', () {
      expect(report.fieldAccuracyByCrop.keys.toSet(), Crop.values.toSet());
    });
  });

  test('a split that was never evaluated stays null, not zero', () {
    final report = ModelReportCodec.decode({
      'schema_version': 1,
      'model': {'variant': 'int8', 'image_size': 224},
      'test_field': {'accuracy': 0.8, 'n': 100},
    });
    expect(report.fieldAccuracy!.rate, 0.8);
    expect(report.labAccuracy, isNull);
    expect(report.labFieldGap, isNull);
    expect(report.fieldAccuracyByCrop, isEmpty);
    expect(report.notALeafRecall, isNull);
    expect(report.unsupportedCropRecall, isNull);
  });

  test('a field rejection measurement wins over the lab one', () {
    final report = ModelReportCodec.decode({
      'schema_version': 1,
      'test_field': {
        'rejection': {
          'other_plant': {'recall': 0.7, 'n': 50},
        },
      },
      'test_lab': {
        'rejection': {
          'other_plant': {'recall': 0.99, 'n': 120},
        },
      },
    });
    expect(report.unsupportedCropRecall!.rate, 0.7);
    expect(report.unsupportedCropRecall!.split, EvalSplit.testField);
  });

  test('an unknown schema is rejected rather than misread', () {
    expect(() => ModelReportCodec.decode({'schema_version': 2}), throwsFormatException);
  });

  test('a missing asset reads as nothing measured', () async {
    final report = await AssetModelReportRepository(_MissingBundle()).load();
    expect(report.fieldAccuracy, isNull);
    expect(report.variant, isNull);
  });
}
