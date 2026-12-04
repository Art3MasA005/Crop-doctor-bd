import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/entities/prediction.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:crop_disease_detector/presentation/features/camera/camera_screen.dart';
import 'package:crop_disease_detector/presentation/features/detail/disease_detail_screen.dart';
import 'package:crop_disease_detector/presentation/features/result/result_screen.dart';
import 'package:crop_disease_detector/presentation/providers/dependencies.dart';
import 'package:crop_disease_detector/presentation/providers/scan_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_camera.dart';
import '../support/test_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

ScanRecord _record(ScanOutcome outcome) => ScanRecord(
  id: 'detail',
  scannedAt: DateTime(2026, 12, 2),
  outcome: outcome,
  image: const IllustrationScanImage('assets/svg/cutout-potato-late-blight.svg'),
);

final _lateBlight = _record(
  const Diagnosis(classId: 'potato___late_blight', crop: Crop.potato, certainty: Certainty.fairlySure),
);

final _notSure = _record(
  const Refusal(
    RefusalReason.notSure,
    bestGuess: Diagnosis(classId: 'rice___brown_spot', crop: Crop.rice, certainty: Certainty.notSure),
  ),
);

final _scrollable = find.descendant(of: find.byType(DiseaseDetailScreen), matching: find.byType(Scrollable));

Future<void> _openResult(WidgetTester tester, ScanRecord record, {Language language = Language.en}) async {
  useDesignSurface(tester);
  await tester.pumpWidget(testHost(ResultScreen(record: record), language: language));
  await settle(tester);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200, scrollable: _scrollable);
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('View details opens the detail with every section unverified', (tester) async {
    await _openResult(tester, _lateBlight);
    await tester.tap(find.text('View details'));
    await settle(tester);

    expect(find.byType(DiseaseDetailScreen), findsOneWidget);
    expect(find.text('Late Blight'), findsOneWidget);
    expect(find.text('Fairly sure'), findsOneWidget);
    for (final title in ['Symptoms', 'Cause', 'What to do', 'Prevention', 'When to consult']) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.text('Not verified yet'), findsNWidgets(5));
  });

  testWidgets('the What to do pill opens the detail too', (tester) async {
    await _openResult(tester, _lateBlight);
    await tester.tap(find.text('What to do'));
    await settle(tester);
    expect(find.byType(DiseaseDetailScreen), findsOneWidget);
  });

  testWidgets('the source line shows on Chemical only', (tester) async {
    await _openResult(tester, _lateBlight);
    await tester.tap(find.text('View details'));
    await settle(tester);

    expect(find.text('Source: not added yet'), findsNothing);
    await _tapVisible(tester, find.text('Chemical'));
    expect(find.text('Source: not added yet'), findsOneWidget);
    await _tapVisible(tester, find.text('Without chemicals'));
    expect(find.text('Source: not added yet'), findsNothing);
  });

  testWidgets('with no sourced guidance the detail shows only placeholders, never advice', (tester) async {
    await _openResult(tester, _lateBlight);
    await tester.tap(find.text('View details'));
    await settle(tester);
    await _tapVisible(tester, find.text('Chemical'));

    const allowed = {
      'Disease found',
      'Late Blight',
      'Potato',
      'Certainty',
      'Fairly sure',
      'Symptoms',
      'Cause',
      'What to do',
      'Without chemicals',
      'Chemical',
      'Prevention',
      'When to consult',
      'Not verified yet',
      'Source: not added yet',
    };
    final shown = tester
        .widgetList<Text>(find.descendant(of: find.byType(DiseaseDetailScreen), matching: find.byType(Text)))
        .map((text) => text.data)
        .toSet();
    expect(shown.difference(allowed), isEmpty, reason: 'anything else would be unsourced content');
  });

  testWidgets('Back returns to the result', (tester) async {
    await _openResult(tester, _lateBlight);
    await tester.tap(find.text('View details'));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);

    expect(find.byType(DiseaseDetailScreen), findsNothing);
    expect(find.text('View details'), findsOneWidget);
  });

  testWidgets('after Show anyway the detail is the guess, with one segment', (tester) async {
    await _openResult(tester, _notSure);
    await tester.tap(find.text('Show anyway'));
    await settle(tester);
    await tester.tap(find.text('View details'));
    await settle(tester);

    expect(find.byType(DiseaseDetailScreen), findsOneWidget);
    expect(find.text('Brown Spot'), findsOneWidget);
    expect(find.text('Not sure'), findsOneWidget);
  });

  testWidgets('Bangla shows one language, Bangla only', (tester) async {
    await _openResult(tester, _lateBlight, language: Language.bn);
    await tester.tap(find.text('বিস্তারিত দেখুন'));
    await settle(tester);

    for (final title in ['লক্ষণ', 'কারণ', 'করণীয়', 'প্রতিরোধ', 'কখন পরামর্শ নেবেন']) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.text('Symptoms'), findsNothing);
  });

  testWidgets('from the camera, Back returns to the result in place', (tester) async {
    const top = ScoredClass(DiseaseClass(index: 0, name: 'potato___late_blight', crop: 'potato', bnName: ''), 0.91);
    useDesignSurface(tester);
    await tester.pumpWidget(
      testHost(
        const CameraScreen(),
        overrides: [
          leafCameraFactoryProvider.overrideWithValue(FakeLeafCamera.new),
          galleryPickerProvider.overrideWithValue(FakeGallery()),
          cameraPermissionHelpProvider.overrideWithValue(FakePermissionHelp()),
          photoStoreProvider.overrideWithValue(FakePhotoStore()),
          classifierLoaderProvider.overrideWithValue(
            () async => FakeClassifier(const Prediction(top: top, topThree: [top], latencyMs: 0)),
          ),
        ],
      ),
    );
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Take photo'));
    await settle(tester);
    await tester.tap(find.text('View details'));
    await settle(tester);
    expect(find.byType(DiseaseDetailScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(find.byType(DiseaseDetailScreen), findsNothing);
    expect(find.text('Late Blight'), findsOneWidget, reason: 'the camera is still showing its result');
  });
}
