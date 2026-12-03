@Tags(['design'])
library;

import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:crop_disease_detector/presentation/features/detail/disease_detail_screen.dart';
import 'package:crop_disease_detector/presentation/features/result/result_screen.dart';
import 'package:crop_disease_detector/presentation/features/result/widgets/sheet_handle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// The result and uncertain sheets (handoff screens 12-18 and 33) and the
/// disease detail (21, 22), rendered
/// over the sample cut-outs. The prototype shows a full-bleed field photo
/// behind the sheet; the sheet itself is what these compare.
///
///   flutter test --tags design --update-goldens
void main() {
  setUpAll(loadAppFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  ScanRecord record(ScanOutcome outcome, String art, {List<String> alternatives = const []}) => ScanRecord(
    id: 'golden',
    scannedAt: DateTime(2026, 12, 2),
    outcome: outcome,
    image: IllustrationScanImage('assets/svg/$art.svg'),
    alternatives: alternatives,
  );

  final lateBlight = record(
    const Diagnosis(classId: 'potato___late_blight', crop: Crop.potato, certainty: Certainty.fairlySure),
    'cutout-potato-late-blight',
    alternatives: ['potato___early_blight', 'potato___healthy'],
  );
  final brownSpot = record(
    const Diagnosis(classId: 'rice___brown_spot', crop: Crop.rice, certainty: Certainty.likely),
    'cutout-rice-brown-spot',
    alternatives: ['rice___tungro', 'rice___bacterial_leaf_blight'],
  );
  final healthy = record(
    const Diagnosis(classId: 'tomato___healthy', crop: Crop.tomato, certainty: Certainty.fairlySure),
    'cutout-tomato-healthy',
  );
  final notSure = record(
    const Refusal(
      RefusalReason.notSure,
      bestGuess: Diagnosis(classId: 'rice___brown_spot', crop: Crop.rice, certainty: Certainty.notSure),
    ),
    'cutout-rice-brown-spot',
    alternatives: ['rice___tungro', 'rice___bacterial_leaf_blight'],
  );
  final notALeaf = record(const Refusal(RefusalReason.notALeaf), 'cutout-stone-not-a-leaf');
  final unsupported = record(const Refusal(RefusalReason.unsupportedCrop), 'cutout-betel-unsupported');

  Future<void> open(WidgetTester tester, ScanRecord scan, {Language language = Language.en}) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(ResultScreen(record: scan), language: language));
    await settle(tester);
  }

  Future<void> compare(String name) => expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));

  testWidgets('12 fairly sure', (tester) async {
    await open(tester, lateBlight);
    await compare('12-result-fairly-sure');
  });

  testWidgets('13 likely, expanded', (tester) async {
    await open(tester, brownSpot);
    await tester.tap(find.byType(SheetHandle));
    await settle(tester);
    await tester.tap(find.text('Other possibilities'));
    await settle(tester);
    await compare('13-result-likely-expanded');
  });

  testWidgets('14 healthy', (tester) async {
    await open(tester, healthy);
    await compare('14-result-healthy');
  });

  testWidgets('15 not sure', (tester) async {
    await open(tester, notSure);
    await compare('15-uncertain-not-sure');
  });

  testWidgets('16 not sure, shown anyway', (tester) async {
    await open(tester, notSure);
    await tester.tap(find.text('Show anyway'));
    await settle(tester);
    expect(find.text('The app is not sure about this'), findsOneWidget);
    await compare('16-uncertain-show-anyway');
  });

  testWidgets('17 not a leaf', (tester) async {
    await open(tester, notALeaf);
    expect(find.text('Show anyway'), findsNothing);
    await compare('17-uncertain-not-a-leaf');
  });

  testWidgets('18 unsupported', (tester) async {
    await open(tester, unsupported);
    expect(find.text('Show anyway'), findsNothing);
    await compare('18-uncertain-unsupported');
  });

  testWidgets('33 bn result', (tester) async {
    await open(tester, lateBlight, language: Language.bn);
    await compare('33-bn-result');
  });

  testWidgets('21 detail, organic', (tester) async {
    await open(tester, lateBlight);
    await tester.tap(find.text('View details'));
    await settle(tester);
    await compare('21-detail-organic');
  });

  testWidgets('22 detail, chemical with the source line', (tester) async {
    await open(tester, lateBlight);
    await tester.tap(find.text('View details'));
    await settle(tester);
    // The handoff frame is scrolled so Symptoms sits at the top.
    final scrollable = find.descendant(of: find.byType(DiseaseDetailScreen), matching: find.byType(Scrollable));
    tester.state<ScrollableState>(scrollable).position.jumpTo(490);
    await tester.pump();
    await tester.tap(find.text('Chemical'));
    await settle(tester);
    await compare('22-detail-chemical');
  });
}
