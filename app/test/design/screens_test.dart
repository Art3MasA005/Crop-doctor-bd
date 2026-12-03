@Tags(['design'])
library;

import 'package:crop_disease_detector/data/sample/sample_scans.dart';
import 'package:crop_disease_detector/domain/entities/app_user.dart';
import 'package:crop_disease_detector/domain/entities/division.dart';
import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/validation/phone_number.dart';
import 'package:crop_disease_detector/presentation/features/auth/sign_in_screen.dart';
import 'package:crop_disease_detector/presentation/features/auth/sign_up_screen.dart';
import 'package:crop_disease_detector/presentation/features/history/history_screen.dart';
import 'package:crop_disease_detector/presentation/features/home/home_screen.dart';
import 'package:crop_disease_detector/presentation/features/profile/profile_screen.dart';
import 'package:crop_disease_detector/presentation/features/settings/settings_screen.dart';
import 'package:crop_disease_detector/presentation/providers/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// Renders each built screen in its settled state for side-by-side
/// comparison with `docs/design/handoff/screens/`.
///
///   flutter test --tags design --update-goldens
void main() {
  setUpAll(loadAppFonts);

  /// Two seconds in 100 ms frames, so animations that start on a later frame
  /// (error fades, border colours) also finish.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shoot(WidgetTester tester, Widget screen, String name, {Language language = Language.en}) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(screen, language: language));
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('02 sign in', (tester) => shoot(tester, const SignInScreen(), '02-signin'));

  testWidgets('03 sign in errors', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const SignInScreen()));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '12');
    await tester.tap(find.text('Sign in').first);
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/03-signin-error.png'));
  });

  testWidgets('04 sign up', (tester) => shoot(tester, const SignUpScreen(), '04-signup'));

  testWidgets('05 sign up filled', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const SignUpScreen()));
    await settle(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Rahima Begum');
    await tester.enterText(fields.at(1), '01712345678');
    await tester.enterText(fields.at(2), 'paddy2024');
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/05-signup-filled.png'));
  });

  Future<void> shootHome(
    WidgetTester tester,
    String name, {
    required bool withScans,
    Language language = Language.en,
  }) async {
    useDesignSurface(tester);
    final auth = FakeAuthRepository(signedIn: FakeAuthRepository.rahima);
    await tester.pumpWidget(
      testHost(const HomeScreen(), auth: auth, scans: withScans ? sampleScans() : const [], language: language),
    );
    // Restore the session the way the splash does before Home appears.
    final container = ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
    await container.read(sessionProvider.future);
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('08 home', (tester) => shootHome(tester, '08-home', withScans: true));
  testWidgets('09 home empty', (tester) => shootHome(tester, '09-home-empty', withScans: false));
  testWidgets('23 history', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const HistoryScreen(), scans: sampleScans()));
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/23-history.png'));
  });

  testWidgets('24 history empty', (tester) => shoot(tester, const HistoryScreen(), '24-history-empty'));

  /// The prototype's profile: Rahima Begum, 01811-223344, Rangpur.
  Future<void> openProfile(WidgetTester tester, {Language language = Language.en}) async {
    useDesignSurface(tester);
    final user = AppUser(name: 'Rahima Begum', phone: PhoneNumber.tryParse('01811223344')!, division: Division.rangpur);
    await tester.pumpWidget(
      testHost(
        const ProfileScreen(),
        auth: FakeAuthRepository(signedIn: user),
        scans: sampleScans(),
        language: language,
      ),
    );
    final container = ProviderScope.containerOf(tester.element(find.byType(ProfileScreen)));
    await container.read(sessionProvider.future);
    await settle(tester);
  }

  testWidgets('25 profile', (tester) async {
    await openProfile(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/25-profile.png'));
  });

  testWidgets('26 profile delete confirm', (tester) async {
    await openProfile(tester);
    // The screenshot is scrolled to the Division field.
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -830));
    await settle(tester);
    await tester.tap(find.text('Delete account'));
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/26-profile-delete-confirm.png'));
  });

  /// The prototype's Settings: Rahima Begum, 01811-223344.
  Future<void> shootSettings(WidgetTester tester, String name, {Language language = Language.en}) async {
    useDesignSurface(tester);
    final user = AppUser(name: 'Rahima Begum', phone: PhoneNumber.tryParse('01811223344')!, division: Division.rangpur);
    await tester.pumpWidget(
      testHost(
        const SettingsScreen(),
        auth: FakeAuthRepository(signedIn: user),
        language: language,
      ),
    );
    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)));
    await container.read(sessionProvider.future);
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('27 settings', (tester) => shootSettings(tester, '27-settings'));

  testWidgets('31 bn sign in', (tester) => shoot(tester, const SignInScreen(), '31-bn-signin', language: Language.bn));
  testWidgets('32 bn home', (tester) => shootHome(tester, '32-bn-home', withScans: true, language: Language.bn));
  testWidgets('34 bn profile', (tester) async {
    await openProfile(tester, language: Language.bn);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/34-bn-profile.png'));
  });
  testWidgets('30 bn settings', (tester) => shootSettings(tester, '30-bn-settings', language: Language.bn));
}
