import 'package:crop_disease_detector/data/sample/sample_scans.dart';
import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/entities/prediction.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:crop_disease_detector/l10n/app_localizations.dart';
import 'package:crop_disease_detector/presentation/features/auth/sign_in_screen.dart';
import 'package:crop_disease_detector/presentation/features/auth/sign_up_screen.dart';
import 'package:crop_disease_detector/presentation/features/camera/camera_screen.dart';
import 'package:crop_disease_detector/presentation/features/history/history_screen.dart';
import 'package:crop_disease_detector/presentation/features/home/home_screen.dart';
import 'package:crop_disease_detector/presentation/features/profile/profile_screen.dart';
import 'package:crop_disease_detector/presentation/features/result/result_screen.dart';
import 'package:crop_disease_detector/presentation/features/result/widgets/sheet_handle.dart';
import 'package:crop_disease_detector/presentation/features/splash/splash_screen.dart';
import 'package:crop_disease_detector/presentation/providers/dependencies.dart';
import 'package:crop_disease_detector/presentation/providers/scan_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_camera.dart';
import '../support/test_app.dart';

/// TASKS M3: every screen must survive the phone's text size at 200%.
///
/// Farmers with weaker eyesight raise the system font size; an overflow there
/// clips the very label they need, so any RenderFlex overflow fails the test.
void main() {
  setUpAll(loadAppFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> host(
    WidgetTester tester,
    Widget screen,
    Language language, {
    List<Override> overrides = const [],
    FakeAuthRepository? auth,
  }) async {
    useDesignSurface(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      testHost(screen, language: language, auth: auth, scans: sampleScans(), overrides: overrides),
    );
    await settle(tester);
    // Guards against a silent clamp somewhere above the screens.
    final context = tester.element(find.byWidget(screen));
    expect(MediaQuery.textScalerOf(context).scale(10), 20);
  }

  ScanRecord record(ScanOutcome outcome, {List<String> alternatives = const []}) => ScanRecord(
    id: 'scale',
    scannedAt: DateTime(2026, 12, 2),
    outcome: outcome,
    image: const IllustrationScanImage('assets/svg/cutout-potato-late-blight.svg'),
    alternatives: alternatives,
  );

  final results = {
    'fairly sure': record(
      const Diagnosis(classId: 'potato___late_blight', crop: Crop.potato, certainty: Certainty.fairlySure),
      alternatives: ['potato___early_blight', 'potato___healthy'],
    ),
    'healthy': record(const Diagnosis(classId: 'tomato___healthy', crop: Crop.tomato, certainty: Certainty.fairlySure)),
    'not sure': record(
      const Refusal(
        RefusalReason.notSure,
        bestGuess: Diagnosis(classId: 'rice___brown_spot', crop: Crop.rice, certainty: Certainty.notSure),
      ),
      alternatives: ['rice___tungro'],
    ),
    'not a leaf': record(const Refusal(RefusalReason.notALeaf)),
    'unsupported': record(const Refusal(RefusalReason.unsupportedCrop)),
  };

  final lateBlight = Prediction(
    top: const ScoredClass(DiseaseClass(index: 0, name: 'potato___late_blight', crop: 'potato', bnName: ''), 0.91),
    topThree: const [
      ScoredClass(DiseaseClass(index: 0, name: 'potato___late_blight', crop: 'potato', bnName: ''), 0.91),
    ],
    latencyMs: 40,
  );

  for (final language in Language.values) {
    group('${language.name} at 2.0x', () {
      for (final entry in results.entries) {
        testWidgets('result: ${entry.key}', (tester) async {
          await host(tester, ResultScreen(record: entry.value), language);
          if (find.byType(SheetHandle).evaluate().isNotEmpty) {
            await tester.tap(find.byType(SheetHandle));
            await settle(tester);
          }
        });
      }

      testWidgets('disease detail', (tester) async {
        await host(tester, ResultScreen(record: results['fairly sure']!), language);
        await tester.tap(find.text(lookupAppLocalizations(Locale(language.name)).viewDetails));
        await settle(tester);
      });

      testWidgets('history', (tester) => host(tester, const HistoryScreen(), language));

      testWidgets('home, guest', (tester) => host(tester, const HomeScreen(), language));

      testWidgets('home, signed in', (tester) async {
        await host(tester, const HomeScreen(), language, auth: FakeAuthRepository(signedIn: FakeAuthRepository.rahima));
      });

      testWidgets('profile, signed in', (tester) async {
        await host(
          tester,
          const ProfileScreen(),
          language,
          auth: FakeAuthRepository(signedIn: FakeAuthRepository.rahima),
        );
      });

      testWidgets('profile, guest', (tester) => host(tester, const ProfileScreen(), language));

      testWidgets('sign in', (tester) => host(tester, const SignInScreen(), language));

      testWidgets('sign up', (tester) => host(tester, const SignUpScreen(), language));

      testWidgets('splash', (tester) => host(tester, const SplashScreen(), language));

      testWidgets('camera', (tester) async {
        await host(
          tester,
          const CameraScreen(),
          language,
          overrides: [
            leafCameraFactoryProvider.overrideWithValue(() => FakeLeafCamera()),
            galleryPickerProvider.overrideWithValue(FakeGallery()),
            cameraPermissionHelpProvider.overrideWithValue(FakePermissionHelp()),
            photoStoreProvider.overrideWithValue(FakePhotoStore()),
            classifierLoaderProvider.overrideWithValue(() async => FakeClassifier(lateBlight)),
          ],
        );
      });
    });
  }
}
