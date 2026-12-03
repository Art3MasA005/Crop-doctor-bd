import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/entities/model_report.dart';
import 'package:crop_disease_detector/domain/entities/prediction.dart';
import 'package:crop_disease_detector/presentation/features/model_info/model_info_screen.dart';
import 'package:crop_disease_detector/presentation/features/reliability/reliability_screen.dart';
import 'package:crop_disease_detector/presentation/features/settings/settings_screen.dart';
import 'package:crop_disease_detector/presentation/providers/model_report_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_model_report.dart';
import '../support/test_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> open(
    WidgetTester tester,
    Widget screen, {
    ModelReport report = sampleModelReport,
    Language language = Language.en,
    List<Override> overrides = const [],
  }) async {
    useDesignSurface(tester);
    await tester.pumpWidget(
      testHost(screen, language: language, overrides: [modelReportOverride(report), ...overrides]),
    );
    await settle(tester);
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);

  group('Reliability', () {
    testWidgets('shows field and lab accuracy, each with its split', (tester) async {
      await open(tester, const ReliabilityScreen());
      expect(find.text('83%'), findsOneWidget);
      expect(find.text('94%'), findsWidgets);
      expect(find.text('test_field'), findsWidgets);
      expect(find.text('test_lab'), findsWidgets);
      expect(find.text('1189 photos'), findsOneWidget);
      expect(find.text('11 points lower'), findsOneWidget);
      expect(find.text('test_lab vs test_field'), findsOneWidget);
    });

    testWidgets('a crop with no field photos says Not measured yet', (tester) async {
      await open(tester, const ReliabilityScreen());
      await scrollTo(tester, find.text('Corn'));
      expect(find.text('53%'), findsOneWidget);
      expect(find.text('62 photos'), findsOneWidget);
      expect(find.text('Not measured yet'), findsOneWidget);
    });

    testWidgets('the two ways of saying no stay apart; the lab-only one says so', (tester) async {
      await open(tester, const ReliabilityScreen());
      await scrollTo(tester, find.text("Leaves of crops it doesn't know"));
      expect(find.text('Photos that are not a leaf'), findsOneWidget);
      expect(find.text('Measured on lab photos only. On real field photos it is likely lower.'), findsOneWidget);
    });

    testWidgets('with nothing measured, no number appears at all', (tester) async {
      await open(tester, const ReliabilityScreen(), report: ModelReport.empty);
      expect(find.textContaining('%'), findsNothing);
      expect(find.textContaining('points'), findsNothing);
      // Field, lab, gap, four crops and two kinds of saying no.
      expect(find.text('Not measured yet'), findsNWidgets(9));
    });

    testWidgets('a gap is not shown without both numbers it joins', (tester) async {
      const report = ModelReport(
        fieldAccuracy: Measurement(rate: 0.8, sampleCount: 10, split: EvalSplit.testField),
        labFieldGap: 0.1,
      );
      await open(tester, const ReliabilityScreen(), report: report);
      expect(find.textContaining('points'), findsNothing);
    });

    testWidgets('lists what the app cannot do', (tester) async {
      await open(tester, const ReliabilityScreen());
      await scrollTo(tester, find.text('It does not replace an agriculture officer'));
      expect(find.text('Only rice, potato, tomato and corn'), findsOneWidget);
    });

    testWidgets('in Bangla the numbers use Bangla digits', (tester) async {
      await open(tester, const ReliabilityScreen(), language: Language.bn);
      expect(find.text('৮৩%'), findsOneWidget);
      expect(find.text('১১ পয়েন্ট কম'), findsOneWidget);
      expect(find.text('test_field'), findsWidgets);
    });
  });

  group('Model info', () {
    const top = ScoredClass(DiseaseClass(index: 0, name: 'rice___brown_spot', crop: 'rice', bnName: ''), 0.914);
    const prediction = Prediction(top: top, topThree: [top], latencyMs: 640);

    testWidgets('before any scan, says so instead of inventing numbers', (tester) async {
      await open(tester, const ModelInfoScreen());
      expect(find.text('INT8 TFLite'), findsOneWidget);
      expect(find.text('224 × 224 px'), findsOneWidget);
      expect(find.text('No scan yet'), findsNWidgets(2));
    });

    testWidgets('after a scan, shows its latency and the raw percentage', (tester) async {
      await open(
        tester,
        const ModelInfoScreen(),
        overrides: [lastPredictionProvider.overrideWith((ref) => prediction)],
      );
      expect(find.text('640 ms'), findsOneWidget);
      expect(find.text('91.4%'), findsOneWidget);
    });

    testWidgets('an unreadable report reads Not measured yet', (tester) async {
      await open(tester, const ModelInfoScreen(), report: ModelReport.empty);
      expect(find.text('Not measured yet'), findsNWidgets(2));
    });
  });

  group('from Settings', () {
    testWidgets('the lime card opens Reliability, and Back returns', (tester) async {
      await open(tester, const SettingsScreen());
      await tester.tap(find.text('How reliable is this?'));
      await settle(tester);
      expect(find.byType(ReliabilityScreen), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').last);
      await settle(tester);
      expect(find.byType(ReliabilityScreen), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('the Model info row opens Model info', (tester) async {
      await open(tester, const SettingsScreen());
      await scrollTo(tester, find.text('Model info'));
      await tester.tap(find.text('Model info'));
      await settle(tester);
      expect(find.byType(ModelInfoScreen), findsOneWidget);
    });
  });

  /// TASKS M3: 200% text. A RenderFlex overflow anywhere on the page (the
  /// scroll view lays out all of it) fails the test.
  group('at 200% text', () {
    const top = ScoredClass(DiseaseClass(index: 0, name: 'rice___brown_spot', crop: 'rice', bnName: ''), 0.914);
    const prediction = Prediction(top: top, topThree: [top], latencyMs: 640);

    for (final language in Language.values) {
      for (final (name, report) in [('measured', sampleModelReport), ('unmeasured', ModelReport.empty)]) {
        testWidgets('${language.name} Reliability, $name', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await open(tester, const ReliabilityScreen(), report: report, language: language);
          expect(tester.takeException(), isNull);
        });
      }
      testWidgets('${language.name} Model info', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await open(
          tester,
          const ModelInfoScreen(),
          language: language,
          overrides: [lastPredictionProvider.overrideWith((ref) => prediction)],
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
