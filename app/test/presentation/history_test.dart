import 'package:crop_disease_detector/data/sample/sample_scans.dart';
import 'package:crop_disease_detector/domain/entities/prediction.dart';
import 'package:crop_disease_detector/presentation/features/camera/camera_screen.dart';
import 'package:crop_disease_detector/presentation/features/history/history_screen.dart';
import 'package:crop_disease_detector/presentation/features/home/home_screen.dart';
import 'package:crop_disease_detector/presentation/features/result/result_screen.dart';
import 'package:crop_disease_detector/presentation/providers/dependencies.dart';
import 'package:crop_disease_detector/presentation/providers/scan_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_camera.dart';
import '../support/test_app.dart';

const _healthy = ScoredClass(DiseaseClass(index: 0, name: 'rice___healthy', crop: 'rice', bnName: ''), 0.9);
const _unused = Prediction(top: _healthy, topThree: [_healthy], latencyMs: 0);

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> openHistory(WidgetTester tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const HistoryScreen(), scans: sampleScans()));
    await settle(tester);
  }

  testWidgets('All lists every scan, refusals included', (tester) async {
    await openHistory(tester);
    for (final title in ['Late Blight', 'Brown Spot', 'Healthy tomato leaf', "This doesn't look like a leaf"]) {
      await tester.scrollUntilVisible(find.text(title), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('a crop filter keeps that crop only; refusals have no crop', (tester) async {
    await openHistory(tester);
    await tester.tap(find.text('Rice'));
    await settle(tester);
    expect(find.text('Brown Spot'), findsOneWidget);
    expect(find.text('Late Blight'), findsNothing);
    expect(find.text("This doesn't look like a leaf"), findsNothing);
  });

  testWidgets('a crop with no scans says so', (tester) async {
    await openHistory(tester);
    await tester.drag(find.text('Tomato'), const Offset(-300, 0));
    await settle(tester);
    await tester.tap(find.text('Corn'));
    await settle(tester);
    expect(find.text('No scans for this crop yet'), findsOneWidget);
  });

  testWidgets('no scans at all shows the empty card and no filters', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const HistoryScreen()));
    await settle(tester);
    expect(find.text('No scans yet'), findsOneWidget);
    expect(find.text('Every leaf you check is saved here, newest first.'), findsOneWidget);
    expect(find.text('All'), findsNothing);
  });

  testWidgets('Home and History swap through the nav, and Back returns Home', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const HomeScreen(), scans: sampleScans()));
    await settle(tester);
    await tester.tap(find.text('History'));
    await settle(tester);
    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing, reason: 'History replaces Home rather than stacking on it');

    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(HistoryScreen), findsNothing);
  });

  testWidgets('a scan opens its result, and back returns to History', (tester) async {
    await openHistory(tester);
    await tester.tap(find.text('Brown Spot'));
    await settle(tester);
    expect(find.byType(ResultScreen), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(find.byType(ResultScreen), findsNothing);
    expect(find.byType(HistoryScreen), findsOneWidget);
  });

  testWidgets("the camera's History button lands on History", (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(
      testHost(
        const HomeScreen(),
        scans: sampleScans(),
        overrides: [
          leafCameraFactoryProvider.overrideWithValue(FakeLeafCamera.new),
          galleryPickerProvider.overrideWithValue(FakeGallery()),
          cameraPermissionHelpProvider.overrideWithValue(FakePermissionHelp()),
          photoStoreProvider.overrideWithValue(FakePhotoStore()),
          classifierLoaderProvider.overrideWithValue(() async => FakeClassifier(_unused)),
        ],
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Scan'));
    await settle(tester);
    expect(find.byType(CameraScreen), findsOneWidget);

    await tester.tap(find.text('History'));
    await settle(tester);
    expect(find.byType(CameraScreen), findsNothing);
    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget, reason: 'Back from History still reaches Home');
  });
}
