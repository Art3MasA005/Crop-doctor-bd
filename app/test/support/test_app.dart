import 'dart:io';

import 'package:crop_disease_detector/domain/entities/app_user.dart';
import 'package:crop_disease_detector/domain/entities/disease_guidance.dart';
import 'package:crop_disease_detector/domain/entities/division.dart';
import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:crop_disease_detector/domain/repositories/auth_repository.dart';
import 'package:crop_disease_detector/domain/repositories/disease_guidance_repository.dart';
import 'package:crop_disease_detector/domain/repositories/scan_history_repository.dart';
import 'package:crop_disease_detector/domain/repositories/settings_repository.dart';
import 'package:crop_disease_detector/domain/validation/phone_number.dart';
import 'package:crop_disease_detector/l10n/app_localizations.dart';
import 'package:crop_disease_detector/presentation/providers/dependencies.dart';
import 'package:crop_disease_detector/presentation/providers/disease_guidance_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The design frame: 390 x 844 logical px at 2x, as the handoff screenshots.
const designSize = Size(390, 844);

/// Loads the bundled TTFs so text renders with the real faces, not Ahem.
Future<void> loadAppFonts() async {
  const families = {
    'Outfit': ['Regular', 'Medium', 'SemiBold', 'Bold'],
    'Hind Siliguri': ['Regular', 'Medium', 'SemiBold'],
    'Baloo Da 2': ['Medium', 'SemiBold', 'Bold'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    final file = entry.key.replaceAll(' ', '');
    for (final weight in entry.value) {
      final bytes = File('assets/fonts/$file-$weight.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

void useDesignSurface(WidgetTester tester) {
  tester.view.physicalSize = designSize * 2;
  tester.view.devicePixelRatio = 2;
  tester.view.padding = const FakeViewPadding(top: 46 * 2);
  addTearDown(tester.view.reset);
}

/// Hosts [child] the way CropDoctorApp does, with fake repositories.
Widget testHost(
  Widget child, {
  Language language = Language.en,
  FakeAuthRepository? auth,
  List<ScanRecord> scans = const [],
  DiseaseGuidanceRepository guidance = const NoGuidance(),
  List<Override> overrides = const [],
}) => ProviderScope(
  overrides: [
    ...overrides,
    authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
    settingsRepositoryProvider.overrideWithValue(FakeSettings(language)),
    scanHistoryRepositoryProvider.overrideWithValue(FakeHistory(scans)),
    diseaseGuidanceRepositoryProvider.overrideWithValue(guidance),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: Locale(language.name),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, navigator) => DefaultTextHeightBehavior(
      textHeightBehavior: const TextHeightBehavior(leadingDistribution: TextLeadingDistribution.even),
      child: Material(type: MaterialType.transparency, child: navigator!),
    ),
    home: child,
  ),
);

/// No sourced guidance: every detail section shows its placeholder, as the
/// goldens were drawn.
class NoGuidance implements DiseaseGuidanceRepository {
  const NoGuidance();

  @override
  Future<DiseaseGuidance> forClass(String classId) async => DiseaseGuidance.none;
}

class FakeSettings implements SettingsRepository {
  FakeSettings(this.language);

  @override
  Language language;

  @override
  Future<void> saveLanguage(Language value) async => language = value;
}

class FakeHistory implements ScanHistoryRepository {
  FakeHistory(List<ScanRecord> scans) : scans = [...scans];

  final List<ScanRecord> scans;

  @override
  Future<List<ScanRecord>> loadAll() async => List.unmodifiable(scans);

  @override
  Future<void> save(ScanRecord record) async => scans.insert(0, record);
}

/// Accepts one known account: 01712345678 / secret1.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.signedIn});

  AppUser? signedIn;
  static final rahima = AppUser(
    name: 'Rahima Begum',
    phone: PhoneNumber.tryParse('01712345678')!,
    division: Division.rajshahi,
  );

  @override
  Future<AppUser?> restoreSignedInUser() async => signedIn;

  @override
  Future<AuthResult> signIn({required PhoneNumber phone, required String password}) async =>
      phone == rahima.phone && password == 'secret1'
      ? AuthSuccess(signedIn = rahima)
      : const AuthFailure(AuthFailureReason.wrongCredentials);

  @override
  Future<AppUser> signInWithoutPassword(PhoneNumber phone) async =>
      signedIn = phone == rahima.phone ? rahima : AppUser(name: '', phone: phone);

  @override
  Future<AuthResult> signUp({
    required String name,
    required PhoneNumber phone,
    required Division division,
    required String password,
  }) async {
    if (phone == rahima.phone) return const AuthFailure(AuthFailureReason.phoneAlreadyRegistered);
    return AuthSuccess(signedIn = AppUser(name: name, phone: phone, division: division));
  }

  @override
  Future<void> signOut() async => signedIn = null;

  /// A number that belongs to some other account on this phone.
  static final takenPhone = PhoneNumber.tryParse('01911000000')!;
  bool deleted = false;

  @override
  Future<AuthResult> updateProfile({
    required PhoneNumber current,
    required String name,
    required PhoneNumber phone,
    required Division division,
  }) async {
    if (phone != current && phone == takenPhone) return const AuthFailure(AuthFailureReason.phoneAlreadyRegistered);
    return AuthSuccess(
      signedIn = AppUser(name: name, phone: phone, division: division, photoPath: signedIn?.photoPath),
    );
  }

  @override
  Future<AppUser> setPhoto(PhoneNumber phone, String? photoPath) async => signedIn = signedIn!.withPhoto(photoPath);

  @override
  Future<void> deleteAccount(PhoneNumber phone) async {
    deleted = true;
    signedIn = null;
  }
}
