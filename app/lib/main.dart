import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'app/crop_doctor_app.dart';
import 'data/datasources/account_store.dart';
import 'data/local/prefs_scan_import.dart';
import 'data/local/scan_history_dao.dart';
import 'data/ml/model_explainer.dart';
import 'data/ml/model_repository.dart';
import 'data/repositories/asset_disease_guidance_repository.dart';
import 'data/repositories/asset_model_report_repository.dart';
import 'data/repositories/local_auth_repository.dart';
import 'data/repositories/local_scan_history_repository.dart';
import 'data/repositories/prefs_settings_repository.dart';
import 'data/sample/sample_scans.dart';
import 'data/security/password_hasher.dart';
import 'data/storage/file_photo_store.dart';
import 'data/storage/file_profile_photo_store.dart';
import 'domain/usecases/sign_in.dart';
import 'presentation/device/plugin_leaf_camera.dart';
import 'presentation/providers/dependencies.dart';
import 'presentation/providers/disease_guidance_providers.dart';
import 'presentation/providers/model_report_providers.dart';
import 'presentation/providers/scan_providers.dart';

/// Development only: `flutter run --dart-define=CROP_DOCTOR_SAMPLE_SCANS=true`
/// fills History with the prototype's sample scans, to compare the populated
/// Home against the design screenshots before the camera exists.
const _seedSampleScans = bool.fromEnvironment('CROP_DOCTOR_SAMPLE_SCANS');

/// Composition root: the only file that knows every layer.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();
  final scanDao = await ScanHistoryDao.open(p.join(await getDatabasesPath(), 'crop_doctor.db'));
  await importPrefsScans(prefs, scanDao);

  runApp(
    ProviderScope(
      overrides: [
        // The owner asked for sign-in without any verification for now:
        // any number and password get in. Set back to verifyCredentials when
        // accounts are decided.
        signInPolicyProvider.overrideWithValue(SignInPolicy.acceptAny),
        authRepositoryProvider.overrideWithValue(LocalAuthRepository(AccountStore(prefs), const PasswordHasher())),
        settingsRepositoryProvider.overrideWithValue(PrefsSettingsRepository(prefs)),
        scanHistoryRepositoryProvider.overrideWithValue(
          LocalScanHistoryRepository(scanDao, seed: _seedSampleScans ? sampleScans() : const []),
        ),
        photoStoreProvider.overrideWithValue(const FilePhotoStore()),
        profilePhotoStoreProvider.overrideWithValue(const FileProfilePhotoStore()),
        classifierLoaderProvider.overrideWithValue(ModelRepository.load),
        explainerLoaderProvider.overrideWithValue(ModelExplainer.load),
        modelReportRepositoryProvider.overrideWithValue(AssetModelReportRepository(rootBundle)),
        diseaseGuidanceRepositoryProvider.overrideWithValue(AssetDiseaseGuidanceRepository(rootBundle)),
        leafCameraFactoryProvider.overrideWithValue(PluginLeafCamera.new),
        galleryPickerProvider.overrideWithValue(const PluginGalleryPicker()),
        cameraPermissionHelpProvider.overrideWithValue(const ChannelCameraPermissionHelp()),
      ],
      child: const CropDoctorApp(),
    ),
  );
}
