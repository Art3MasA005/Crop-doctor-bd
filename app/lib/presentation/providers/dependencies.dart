import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/disease_classifier.dart';
import '../../domain/repositories/leaf_explainer.dart';
import '../../domain/repositories/photo_store.dart';
import '../../domain/repositories/profile_photo_store.dart';
import '../../domain/repositories/scan_history_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/change_language.dart';
import '../../domain/usecases/load_scan_history.dart';
import '../../domain/usecases/profile_photo.dart';
import '../../domain/usecases/restore_session.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up.dart';
import '../../domain/usecases/update_profile.dart';

/// Repository seams. Presentation depends only on the domain interfaces; the
/// composition root (main.dart) overrides these with data-layer classes, and
/// tests override them with fakes.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError('Override authRepositoryProvider in main.dart'),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError('Override settingsRepositoryProvider in main.dart'),
);

final scanHistoryRepositoryProvider = Provider<ScanHistoryRepository>(
  (ref) => throw UnimplementedError('Override scanHistoryRepositoryProvider in main.dart'),
);

final photoStoreProvider = Provider<PhotoStore>(
  (ref) => throw UnimplementedError('Override photoStoreProvider in main.dart'),
);

final profilePhotoStoreProvider = Provider<ProfilePhotoStore>(
  (ref) => throw UnimplementedError('Override profilePhotoStoreProvider in main.dart'),
);

/// Loads the on-device model. Called once, the first time a scan needs it,
/// and again only after "Try again" on a model that could not start.
final classifierLoaderProvider = Provider<Future<DiseaseClassifier> Function()>(
  (ref) => throw UnimplementedError('Override classifierLoaderProvider in main.dart'),
);

/// Loads the Grad-CAM model behind the result overlay. Null -- the default,
/// and what tests get unless they ask -- means the app has none, and the
/// result screen shows no overlay toggle.
final explainerLoaderProvider = Provider<Future<LeafExplainer> Function()?>((ref) => null);

/// How strict sign-in is. Overridden in main.dart.
final signInPolicyProvider = Provider<SignInPolicy>((ref) => SignInPolicy.verifyCredentials);

final signInProvider = Provider(
  (ref) => SignIn(ref.watch(authRepositoryProvider), policy: ref.watch(signInPolicyProvider)),
);
final signUpProvider = Provider((ref) => SignUp(ref.watch(authRepositoryProvider)));
final signOutProvider = Provider((ref) => SignOut(ref.watch(authRepositoryProvider)));
final restoreSessionProvider = Provider((ref) => RestoreSession(ref.watch(authRepositoryProvider)));
final changeLanguageProvider = Provider((ref) => ChangeLanguage(ref.watch(settingsRepositoryProvider)));
final loadScanHistoryProvider = Provider((ref) => LoadScanHistory(ref.watch(scanHistoryRepositoryProvider)));
final updateProfileProvider = Provider((ref) => UpdateProfile(ref.watch(authRepositoryProvider)));
final profilePhotoProvider = Provider(
  (ref) => ProfilePhoto(ref.watch(authRepositoryProvider), ref.watch(profilePhotoStoreProvider)),
);
final deleteAccountProvider = Provider(
  (ref) => DeleteAccount(ref.watch(authRepositoryProvider), ref.watch(profilePhotoStoreProvider)),
);
