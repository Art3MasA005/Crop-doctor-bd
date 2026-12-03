import 'dart:typed_data';

import 'package:crop_disease_detector/data/sample/sample_scans.dart';
import 'package:crop_disease_detector/domain/entities/app_user.dart';
import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/repositories/profile_photo_store.dart';
import 'package:crop_disease_detector/domain/validation/phone_number.dart';
import 'package:crop_disease_detector/presentation/device/leaf_camera.dart';
import 'package:crop_disease_detector/presentation/features/auth/sign_in_screen.dart';
import 'package:crop_disease_detector/presentation/features/auth/sign_up_screen.dart';
import 'package:crop_disease_detector/presentation/features/history/history_screen.dart';
import 'package:crop_disease_detector/presentation/features/home/home_screen.dart';
import 'package:crop_disease_detector/presentation/features/profile/profile_screen.dart';
import 'package:crop_disease_detector/presentation/providers/dependencies.dart';
import 'package:crop_disease_detector/presentation/providers/language_controller.dart';
import 'package:crop_disease_detector/presentation/providers/scan_providers.dart';
import 'package:crop_disease_detector/presentation/widgets/toast/toast_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class _Gallery implements GalleryPicker {
  @override
  Future<Uint8List?> pick() async => Uint8List(4);
}

class _PhotoStore implements ProfilePhotoStore {
  _PhotoStore({this.reject});

  final PhotoRejection? reject;
  final deleted = <String>[];

  @override
  Future<String> saveSquare(Uint8List picked) async {
    if (reject != null) throw ProfilePhotoRejected(reject!);
    return '/fake/profile.jpg';
  }

  @override
  Future<void> delete(String path) async => deleted.add(path);
}

void main() {
  setUpAll(loadAppFonts);

  final rahima = FakeAuthRepository.rahima;

  /// Home with [user] signed in, then the avatar tapped: Profile on top of
  /// Home, as in the app.
  Future<FakeAuthRepository> openProfile(
    WidgetTester tester, {
    AppUser? user,
    bool guest = false,
    Language language = Language.en,
    _PhotoStore? photos,
  }) async {
    useDesignSurface(tester);
    final auth = FakeAuthRepository(signedIn: guest ? null : user ?? rahima);
    await tester.pumpWidget(
      testHost(
        const HomeScreen(),
        auth: auth,
        language: language,
        scans: sampleScans(),
        overrides: [
          galleryPickerProvider.overrideWithValue(_Gallery()),
          profilePhotoStoreProvider.overrideWithValue(photos ?? _PhotoStore()),
        ],
      ),
    );
    await settle(tester);
    await tester.tap(find.bySemanticsLabel(RegExp(language == Language.bn ? 'প্রোফাইল' : 'Open profile')));
    await settle(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);
    return auth;
  }

  String? lastToast(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator))).read(toastControllerProvider).value?.text;

  Future<void> reveal(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).last);

  testWidgets("Home's avatar opens Profile with the user and their scan counts; Back returns", (tester) async {
    await openProfile(tester);
    expect(find.text('Rahima Begum'), findsWidgets);
    expect(find.text('01712-345678 · Rajshahi'), findsOneWidget);
    expect(find.text('Add photo'), findsOneWidget);
    expect(find.text('Remove photo'), findsNothing);
    expect(find.bySemanticsLabel('5 Scans'), findsOneWidget);
    expect(find.bySemanticsLabel('2 Diseases found'), findsOneWidget);
    expect(find.bySemanticsLabel('1 Healthy'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Save checks the fields like sign up', (tester) async {
    await openProfile(tester);
    await tester.enterText(find.byType(TextField).at(0), 'R');
    await tester.enterText(find.byType(TextField).at(1), '12');
    await reveal(tester, find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter a valid Bangladeshi mobile number'), findsOneWidget);
    expect(lastToast(tester), isNull);
  });

  testWidgets('saving updates the header in place, toasts, and Home greets the new name', (tester) async {
    final auth = await openProfile(tester);
    await tester.enterText(find.byType(TextField).at(0), 'Amina Khatun');
    await tester.enterText(find.byType(TextField).at(1), '01811223344');
    await reveal(tester, find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await settle(tester);

    expect(lastToast(tester), 'Profile updated');
    expect(auth.signedIn?.phone, PhoneNumber.tryParse('01811223344'));
    await tester.scrollUntilVisible(
      find.text('01811-223344 · Rajshahi'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Amina Khatun'), findsWidgets);

    await tester.scrollUntilVisible(find.bySemanticsLabel('Back'), -200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(find.text('Hi, Amina'), findsOneWidget);
  });

  testWidgets("another account's number is refused next to the field", (tester) async {
    await openProfile(tester);
    await tester.enterText(find.byType(TextField).at(1), '01911000000');
    await reveal(tester, find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect(find.text('This number already has an account'), findsOneWidget);
    expect(lastToast(tester), isNull);
  });

  testWidgets('signed in by number only: details shown, Save off with the reason, no photo or delete', (tester) async {
    final numberOnly = AppUser(name: '', phone: PhoneNumber.tryParse('01911000000')!);
    final auth = await openProfile(tester, user: numberOnly);
    expect(find.text('No name'), findsOneWidget);
    expect(find.text('Add photo'), findsNothing);
    expect(find.bySemanticsLabel('Add photo'), findsNothing, reason: 'the camera badge is gone too');

    await reveal(tester, find.text('Save changes'));
    expect(find.text('Create an account to save these details.'), findsOneWidget);
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect(auth.signedIn, same(numberOnly));
    expect(lastToast(tester), isNull);

    await reveal(tester, find.text('Sign out'));
    expect(find.text('Delete account'), findsNothing);
  });

  testWidgets('a photo is added, then can be changed or removed', (tester) async {
    final photos = _PhotoStore();
    await openProfile(tester, photos: photos);
    await tester.tap(find.text('Add photo'));
    await settle(tester);
    expect(lastToast(tester), 'Profile photo updated');
    expect(find.text('Change photo'), findsOneWidget);

    await tester.tap(find.text('Remove photo'));
    await settle(tester);
    expect(lastToast(tester), 'Photo removed');
    expect(photos.deleted, ['/fake/profile.jpg']);
    expect(find.text('Add photo'), findsOneWidget);
  });

  testWidgets('a file that is not a picture is refused with a toast', (tester) async {
    await openProfile(tester, photos: _PhotoStore(reject: PhotoRejection.notAnImage));
    await tester.tap(find.text('Add photo'));
    await settle(tester);
    expect(lastToast(tester), 'Please choose an image');
    expect(find.text('Remove photo'), findsNothing);
  });

  testWidgets('Delete account asks first; Cancel keeps everything', (tester) async {
    final auth = await openProfile(tester);
    await reveal(tester, find.text('Delete account'));
    await tester.tap(find.text('Delete account'));
    await settle(tester);
    expect(find.text('Delete your account?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.text('Delete your account?'), findsNothing);
    expect(auth.deleted, isFalse);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('confirming Delete account removes it and goes to Sign in', (tester) async {
    final auth = await openProfile(tester);
    await reveal(tester, find.text('Delete account'));
    await tester.tap(find.text('Delete account'));
    await settle(tester);
    // The sheet's button, above the link underneath.
    await tester.tap(find.text('Delete account').last);
    await settle(tester);
    expect(auth.deleted, isTrue);
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(lastToast(tester), 'Account deleted');
  });

  testWidgets('Sign out goes to Sign in', (tester) async {
    final auth = await openProfile(tester);
    await reveal(tester, find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await settle(tester);
    expect(auth.signedIn, isNull);
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(lastToast(tester), 'Signed out');
  });

  testWidgets('My scans goes to History, which replaces Home', (tester) async {
    await openProfile(tester);
    await reveal(tester, find.text('My scans'));
    await tester.tap(find.text('My scans'));
    await settle(tester);
    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('the Language row shows English in use and switches to Bangla', (tester) async {
    await openProfile(tester);
    await reveal(tester, find.text('Language'));
    expect(find.bySemanticsLabel('Language. English. বাংলা'), findsOneWidget);
    await tester.tap(find.text('Language'));
    await settle(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(Navigator)));
    expect(container.read(languageProvider), Language.bn);
  });

  testWidgets('in Bangla the counts use Bangla digits', (tester) async {
    await openProfile(tester, language: Language.bn);
    expect(find.bySemanticsLabel('৫ স্ক্যান'), findsOneWidget);
    expect(find.bySemanticsLabel('২ রোগ পাওয়া গেছে'), findsOneWidget);
  });

  testWidgets('a guest sees why to sign in, and both ways in', (tester) async {
    await openProfile(tester, guest: true);
    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Personal details'), findsNothing);
    expect(find.text('Create an account'), findsOneWidget);
    await tester.tap(find.text('Create an account'));
    await settle(tester);
    expect(find.byType(SignUpScreen), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await settle(tester);
    expect(find.byType(SignInScreen), findsOneWidget);
  });
}
