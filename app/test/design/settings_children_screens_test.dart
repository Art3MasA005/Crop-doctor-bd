@Tags(['design'])
library;

import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/entities/model_report.dart';
import 'package:crop_disease_detector/presentation/features/model_info/model_info_screen.dart';
import 'package:crop_disease_detector/presentation/features/reliability/reliability_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_model_report.dart';
import '../support/test_app.dart';

/// Settings' children, for comparison with `docs/design/handoff/screens/`
/// 28 and 29. The handoff draws them unmeasured ("Not measured yet",
/// "(sample)"); the `-measured` goldens show the real report's layout.
///
///   flutter test --tags design --update-goldens
void main() {
  setUpAll(loadAppFonts);

  Future<void> shoot(
    WidgetTester tester,
    Widget screen,
    String name, {
    ModelReport report = ModelReport.empty,
    Language language = Language.en,
  }) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(screen, language: language, overrides: [modelReportOverride(report)]));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('28 reliability', (tester) => shoot(tester, const ReliabilityScreen(), '28-reliability'));

  testWidgets(
    '28 reliability, measured',
    (tester) => shoot(tester, const ReliabilityScreen(), '28-reliability-measured', report: sampleModelReport),
  );

  testWidgets(
    '28 reliability, Bangla',
    (tester) => shoot(
      tester,
      const ReliabilityScreen(),
      '28-bn-reliability-measured',
      report: sampleModelReport,
      language: Language.bn,
    ),
  );

  testWidgets(
    '29 model info',
    (tester) => shoot(tester, const ModelInfoScreen(), '29-model-info', report: sampleModelReport),
  );
}
