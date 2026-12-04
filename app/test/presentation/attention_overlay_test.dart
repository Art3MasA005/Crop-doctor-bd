import 'dart:io';
import 'dart:typed_data';

import 'package:crop_disease_detector/domain/entities/attention_map.dart';
import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:crop_disease_detector/domain/repositories/leaf_explainer.dart';
import 'package:crop_disease_detector/presentation/features/result/scan_result_view.dart';
import 'package:crop_disease_detector/presentation/features/result/widgets/attention_painter.dart';
import 'package:crop_disease_detector/presentation/providers/dependencies.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../support/test_app.dart';

class FakeExplainer implements LeafExplainer {
  FakeExplainer({this.fails = false, this.raw = const [0, 1, 2, 4]});

  final bool fails;
  final List<double> raw;
  final calls = <String>[];

  @override
  Future<AttentionMap> explain(Uint8List imageBytes, String classId) async {
    calls.add(classId);
    if (fails) throw StateError('broken model');
    return AttentionMap.fromRaw(rows: 2, columns: 2, raw: raw, photoWidth: 40, photoHeight: 30);
  }

  @override
  void dispose() {}
}

final _photo = img.encodePng(img.Image(width: 40, height: 30)..clear(img.ColorRgb8(90, 140, 60)));

const _lateBlight = Diagnosis(classId: 'potato___late_blight', crop: Crop.potato, certainty: Certainty.fairlySure);

ScanRecord _record(ScanOutcome outcome, {ScanImage image = const PhotoScanImage('/unused.jpg')}) =>
    ScanRecord(id: 'scan-1', scannedAt: DateTime(2026, 12, 4), outcome: outcome, image: image);

Widget _view(ScanRecord record, {FakeExplainer? explainer, Uint8List? bytes}) => testHost(
  ScanResultView(
    record: record,
    photoBytes: bytes,
    onBack: () {},
    onRetake: () {},
    onHome: () {},
    onDetails: () {},
  ),
  overrides: [if (explainer != null) explainerLoaderProvider.overrideWithValue(() async => explainer)],
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder get _spotlight => find.byWidgetPredicate((w) => w is CustomPaint && w.painter is AttentionPainter);

void main() {
  group('AttentionPainter', () {
    test('lit where the model looked, darkest where it did not', () {
      expect(AttentionPainter.dimFor(1), 0);
      expect(AttentionPainter.dimFor(0), AttentionPainter.maxDim);
      expect(AttentionPainter.dimFor(0.5), closeTo(AttentionPainter.maxDim / 2, 1e-9));
    });

    test('lays the map over the photo as BoxFit.cover shows it, not over the box', () {
      // A 4:3 photo in a square box overflows left and right equally.
      final rect = AttentionPainter.photoRect(const Size(300, 300), 400, 300);
      expect(rect.height, 300);
      expect(rect.width, 400);
      expect(rect.left, -50);
    });
  });

  testWidgets('no toggle in a build without the Grad-CAM model', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(_view(_record(_lateBlight), bytes: _photo));
    await _settle(tester);
    expect(find.bySemanticsLabel('Show where the app looked'), findsNothing);
  });

  testWidgets('no toggle over a sample cut-out: only a real photo is explained', (tester) async {
    useDesignSurface(tester);
    final explainer = FakeExplainer();
    final record = _record(_lateBlight, image: const IllustrationScanImage('assets/svg/cutout-potato-late-blight.svg'));
    await tester.pumpWidget(_view(record, explainer: explainer));
    await _settle(tester);
    expect(find.bySemanticsLabel('Show where the app looked'), findsNothing);
  });

  testWidgets('nothing is computed until the toggle is tapped; then the spotlight explains the shown class', (
    tester,
  ) async {
    useDesignSurface(tester);
    final explainer = FakeExplainer();
    await tester.pumpWidget(_view(_record(_lateBlight), explainer: explainer, bytes: _photo));
    await _settle(tester);
    expect(explainer.calls, isEmpty);
    expect(_spotlight, findsNothing);

    await tester.tap(find.bySemanticsLabel('Show where the app looked'));
    await _settle(tester);
    expect(explainer.calls, ['potato___late_blight']);
    expect(_spotlight, findsOneWidget);
    expect(find.text('The bright parts are where the app looked'), findsOneWidget);

    // Off fades out; on again reuses the map instead of re-running the model.
    await tester.tap(find.bySemanticsLabel('Hide where the app looked'));
    await _settle(tester);
    expect(find.text('The bright parts are where the app looked'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Show where the app looked'));
    await _settle(tester);
    expect(explainer.calls, hasLength(1));
  });

  testWidgets('a scan opened from History is explained from its saved photo, inside the print', (tester) async {
    useDesignSurface(tester);
    final dir = await tester.runAsync(() => Directory.systemTemp.createTemp('cam'));
    addTearDown(() => dir!.delete(recursive: true));
    final file = File('${dir!.path}${Platform.pathSeparator}scan-1.jpg');
    await tester.runAsync(() => file.writeAsBytes(_photo));

    final explainer = FakeExplainer();
    await tester.pumpWidget(_view(_record(_lateBlight, image: PhotoScanImage(file.path)), explainer: explainer));
    await _settle(tester);
    await tester.tap(find.bySemanticsLabel('Show where the app looked'));
    await tester.pump();
    // The photo is read from disk: real I/O, outside the fake clock.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await _settle(tester);

    expect(explainer.calls, ['potato___late_blight']);
    expect(_spotlight, findsOneWidget);
    // Clipped with the square print, not laid over the whole photo area.
    expect(find.ancestor(of: _spotlight, matching: find.byType(ClipRRect)), findsOneWidget);
  });

  testWidgets('a model failure says so instead of silently showing nothing', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(_view(_record(_lateBlight), explainer: FakeExplainer(fails: true), bytes: _photo));
    await _settle(tester);
    await tester.tap(find.bySemanticsLabel('Show where the app looked'));
    await _settle(tester);
    expect(find.text("Couldn't show this for this photo"), findsOneWidget);
  });

  testWidgets('an all-zero map draws nothing and says nothing stood out', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(
      _view(_record(_lateBlight), explainer: FakeExplainer(raw: const [0, 0, 0, 0]), bytes: _photo),
    );
    await _settle(tester);
    await tester.tap(find.bySemanticsLabel('Show where the app looked'));
    await _settle(tester);
    expect(find.text('No part of the photo stood out'), findsOneWidget);
  });

  testWidgets('not offered while the app declines to name a disease', (tester) async {
    useDesignSurface(tester);
    final notSure = _record(
      Refusal(
        RefusalReason.notSure,
        bestGuess: _lateBlight.copyWithCertainty(Certainty.notSure),
      ),
    );
    await tester.pumpWidget(_view(notSure, explainer: FakeExplainer(), bytes: _photo));
    await _settle(tester);
    expect(find.bySemanticsLabel('Show where the app looked'), findsNothing);
  });
}

extension on Diagnosis {
  Diagnosis copyWithCertainty(Certainty c) => Diagnosis(classId: classId, crop: crop, certainty: c);
}
