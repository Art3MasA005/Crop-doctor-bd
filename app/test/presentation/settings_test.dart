import 'package:crop_disease_detector/data/sample/sample_scans.dart';
import 'package:crop_disease_detector/domain/entities/app_user.dart';
import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/repositories/settings_repository.dart';
import 'package:crop_disease_detector/domain/validation/phone_number.dart';
import 'package:crop_disease_detector/presentation/features/auth/sign_in_screen.dart';
import 'package:crop_disease_detector/presentation/features/home/home_screen.dart';
import 'package:crop_disease_detector/presentation/features/profile/profile_screen.dart';
import 'package:crop_disease_detector/presentation/features/settings/settings_screen.dart';
import 'package:crop_disease_detector/presentation/providers/dependencies.dart';
import 'package:crop_disease_detector/presentation/providers/language_controller.dart';
import 'package:crop_disease_detector/presentation/widgets/segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadAppFonts);

  /// Home with [user] signed in (or a guest), then the gear tapped.
  Future<void> openSettings(
    WidgetTester tester, {
    AppUser? user,
    bool guest = false,
    Language language = Language.en,
  }) async {
    useDesignSurface(tester);
    await tester.pumpWidget(
      testHost(
        const HomeScreen(),
        auth: FakeAuthRepository(signedIn: guest ? null : user ?? FakeAuthRepository.rahima),
        scans: sampleScans(),
        language: language,
      ),
    );
    await settle(tester);
    await tester.tap(find.bySemanticsLabel(language == Language.bn ? 'সেটিংস' : 'Settings'));
    await settle(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  SettingsRepository settingsOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator))).read(settingsRepositoryProvider);

  Future<void> reveal(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).last);

  testWidgets("Home's gear opens Settings with the account, in the handoff's order; Back returns", (tester) async {
    await openSettings(tester);
    expect(find.text('Rahima Begum'), findsOneWidget);
    expect(find.text('01712-345678'), findsOneWidget);

    final order = ['Edit profile', 'How reliable is this?', 'Language', 'Model info', 'About'];
    for (final label in order) {
      await reveal(tester, find.text(label));
    }
    final ys = [for (final label in order) tester.getTopLeft(find.text(label)).dy];
    expect(ys, orderedEquals([...ys]..sort()));
    expect(find.text('Advanced'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsOneWidget);

    await tester.scrollUntilVisible(find.bySemanticsLabel('Back'), -200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('someone signed in by number only sees "Signed in" instead of a name', (tester) async {
    await openSettings(
      tester,
      user: AppUser(name: '', phone: PhoneNumber.tryParse('01811223344')!),
    );
    expect(find.text('Signed in'), findsOneWidget);
    expect(find.text('01811-223344'), findsOneWidget);
  });

  testWidgets('a guest sees "No account" and Sign in, which leaves for the sign-in screen', (tester) async {
    await openSettings(tester, guest: true);
    expect(find.text('No account'), findsOneWidget);
    expect(find.text('Sign in to keep your scan history if you change phones.'), findsOneWidget);
    expect(find.text('Edit profile'), findsNothing);
    await tester.tap(find.text('Sign in'));
    await settle(tester);
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('Edit profile swaps to Profile, whose Settings row swaps back; Back is Home', (tester) async {
    await openSettings(tester);
    await tester.tap(find.text('Edit profile'));
    await settle(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);

    await reveal(tester, find.text('Settings'));
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(ProfileScreen), findsNothing);

    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  // testHost pins MaterialApp's locale, so a switch shows in the provider
  // and the saved setting rather than in the rendered strings.
  Language appLanguage(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator))).read(languageProvider);

  Language switchShows(WidgetTester tester) =>
      tester.widget<SegmentedControl<Language>>(find.byType(SegmentedControl<Language>)).selected;

  testWidgets('বাংলা slides the switch first, then switches the app after 320 ms and saves it', (tester) async {
    await openSettings(tester);
    await reveal(tester, find.text('বাংলা'));
    await tester.tap(find.text('বাংলা'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(switchShows(tester), Language.bn, reason: 'the indicator moves at once');
    expect(appLanguage(tester), Language.en, reason: 'the app waits 320 ms before switching');

    await tester.pump(const Duration(milliseconds: 150));
    expect(appLanguage(tester), Language.bn);
    await settle(tester);
    expect(settingsOf(tester).language, Language.bn);
    expect(switchShows(tester), Language.bn);

    await tester.tap(find.text('English'));
    await settle(tester);
    expect(appLanguage(tester), Language.en);
    expect(settingsOf(tester).language, Language.en);
  });

  testWidgets('tapping back to the current language before 320 ms changes nothing', (tester) async {
    await openSettings(tester);
    await reveal(tester, find.text('বাংলা'));
    await tester.tap(find.text('বাংলা'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('English'));
    await settle(tester);
    expect(appLanguage(tester), Language.en);
    expect(switchShows(tester), Language.en);
  });

  testWidgets('with reduced motion the language switches at once', (tester) async {
    await openSettings(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    await reveal(tester, find.text('বাংলা'));
    await tester.tap(find.text('বাংলা'));
    await tester.pump();
    expect(appLanguage(tester), Language.bn);
  });

  testWidgets('in Bangla, About gives the version in Bangla digits', (tester) async {
    await openSettings(tester, language: Language.bn);
    expect(find.text('সেটিংস'), findsWidgets);
    await reveal(tester, find.text('সংস্করণ ১.০.০'));
    expect(find.text('সংস্করণ ১.০.০'), findsOneWidget);
  });

  testWidgets('Settings never shows a percentage (only Model info may)', (tester) async {
    await openSettings(tester);
    final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
    expect(texts.where((t) => t.contains('%')), isEmpty);
  });

  // Settings is pumped on its own: Home's nav bar has its own text-scale
  // check, and this one should fail only for Settings.
  Future<void> pumpSettingsAlone(WidgetTester tester, {required Language language, required bool guest}) async {
    useDesignSurface(tester);
    await tester.pumpWidget(
      testHost(
        const SettingsScreen(),
        auth: FakeAuthRepository(signedIn: guest ? null : FakeAuthRepository.rahima),
        language: language,
      ),
    );
    await settle(tester);
  }

  for (final language in Language.values) {
    testWidgets('at 200% text in ${language.name}, every card lays out without overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final guest in [false, true]) {
        await pumpSettingsAlone(tester, language: language, guest: guest);
        await reveal(tester, find.text(language == Language.bn ? 'অ্যাপ সম্পর্কে' : 'About'));
        expect(tester.takeException(), isNull);
      }
    });
  }
}
