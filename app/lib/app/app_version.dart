/// The version shown in Settings → About.
///
/// Kept by hand rather than read at runtime, which would need a new
/// dependency (package_info_plus). `test/app/app_version_test.dart` fails
/// if this drifts from `version:` in pubspec.yaml.
const appVersion = '1.0.0';
