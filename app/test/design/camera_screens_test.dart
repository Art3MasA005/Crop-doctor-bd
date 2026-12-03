@Tags(['design'])
library;

import 'dart:async';

import 'package:crop_disease_detector/domain/entities/prediction.dart';
import 'package:crop_disease_detector/domain/repositories/disease_classifier.dart';
import 'package:crop_disease_detector/presentation/device/leaf_camera.dart';
import 'package:crop_disease_detector/presentation/features/camera/camera_screen.dart';
import 'package:crop_disease_detector/presentation/providers/dependencies.dart';
import 'package:crop_disease_detector/presentation/providers/scan_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_camera.dart';
import '../support/test_app.dart';

/// The camera screen's states (handoff screens 10, 11, 19, 20) with a still
/// scene in place of the live preview.
///
///   flutter test --tags design --update-goldens
void main() {
  setUpAll(loadAppFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final lateBlight = Prediction(
    top: const ScoredClass(DiseaseClass(index: 0, name: 'potato___late_blight', crop: 'potato', bnName: ''), 0.91),
    topThree: const [
      ScoredClass(DiseaseClass(index: 0, name: 'potato___late_blight', crop: 'potato', bnName: ''), 0.91),
      ScoredClass(DiseaseClass(index: 1, name: 'potato___early_blight', crop: 'potato', bnName: ''), 0.05),
    ],
    latencyMs: 40,
  );

  Future<void> open(
    WidgetTester tester, {
    CameraStart camera = CameraStart.ready,
    Future<DiseaseClassifier> Function()? loader,
  }) async {
    useDesignSurface(tester);
    await tester.pumpWidget(
      testHost(
        const CameraScreen(),
        overrides: [
          leafCameraFactoryProvider.overrideWithValue(() => FakeLeafCamera(result: camera)),
          galleryPickerProvider.overrideWithValue(FakeGallery()),
          cameraPermissionHelpProvider.overrideWithValue(FakePermissionHelp()),
          photoStoreProvider.overrideWithValue(FakePhotoStore()),
          classifierLoaderProvider.overrideWithValue(loader ?? () async => FakeClassifier(lateBlight)),
        ],
      ),
    );
    await settle(tester);
  }

  Future<void> compare(String name) => expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));

  testWidgets('10 live', (tester) async {
    await open(tester);
    await compare('10-camera-live');
  });

  testWidgets('11 analysing, then the result in place', (tester) async {
    final reply = Completer<void>();
    await open(tester, loader: () async => FakeClassifier(lateBlight, reply: reply));
    // Decoding needs real async; done up front, the frozen photo shows at once.
    final context = tester.element(find.byType(CameraScreen));
    await tester.runAsync(() => precacheImage(MemoryImage(fakePhoto), context));
    await tester.tap(find.bySemanticsLabel('Take photo'));
    // Mid-way through the scan: the flash has faded, the sheet is in.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Checking the leaf…'), findsOneWidget);
    await compare('11-camera-analysing');

    reply.complete();
    await settle(tester);
    expect(find.text('Late Blight'), findsOneWidget, reason: 'the result replaces the camera');
  });

  testWidgets('19 no permission', (tester) async {
    await open(tester, camera: CameraStart.denied);
    expect(find.text('Allow camera'), findsOneWidget);
    await compare('19-camera-no-permission');
  });

  testWidgets('20 model error', (tester) async {
    await open(tester, loader: () async => throw StateError('no model'));
    expect(find.text('Try again'), findsOneWidget);
    expect(find.textContaining('no model'), findsNothing, reason: 'the farmer never sees the exception');
    await compare('20-camera-model-error');
  });
}
