import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../domain/entities/scan_record.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/camera/camera_screen.dart';
import '../features/detail/disease_detail_screen.dart';
import '../features/history/history_screen.dart';
import '../features/home/home_screen.dart';
import '../features/model_info/model_info_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/reliability/reliability_screen.dart';
import '../features/result/result_screen.dart';
import '../features/settings/settings_screen.dart';
import 'app_route.dart';

/// Every screen change in one place, each with the transition the handoff's
/// depth table assigns to it.
abstract final class AppNavigator {
  /// Splash -> Sign in. The splash leaves with its own fade-and-grow.
  static void fromSplashToSignIn(BuildContext context) => Navigator.of(
    context,
  ).pushReplacement(AppRoute<void>(builder: (_) => const SignInScreen(), transition: ScreenTransition.splash));

  /// Splash -> Home, for a user who stayed signed in.
  static void fromSplashToHome(BuildContext context) => Navigator.of(
    context,
  ).pushReplacement(AppRoute<void>(builder: (_) => const HomeScreen(), transition: ScreenTransition.splash));

  /// Sign in (depth -2) -> Sign up (depth -1): forward.
  static void openSignUp(BuildContext context) => Navigator.of(
    context,
  ).push(AppRoute<void>(builder: (_) => const SignUpScreen(), transition: ScreenTransition.forward));

  /// Sign up -> Sign in: back, which is popping the forward route.
  static void backToSignIn(BuildContext context) => Navigator.of(context).pop();

  /// Auth -> app: cross-fade, and the auth screens leave the stack.
  static void enterApp(BuildContext context) => Navigator.of(context).pushAndRemoveUntil(
    AppRoute<void>(builder: (_) => const HomeScreen(), transition: ScreenTransition.fade),
    (_) => false,
  );

  /// Home (depth 0) -> Camera (depth 1): up. Popping it plays "down".
  static void openCamera(BuildContext context) =>
      Navigator.of(context).push(AppRoute<void>(builder: (_) => const CameraScreen(), transition: ScreenTransition.up));

  static void closeCamera(BuildContext context) => Navigator.of(context).pop();

  /// Home -> a saved scan's result. In the prototype this is the camera
  /// screen in result mode, so it arrives the same way: up.
  static void openResult(BuildContext context, ScanRecord record) => Navigator.of(context).push(
    AppRoute<void>(
      builder: (_) => ResultScreen(record: record),
      transition: ScreenTransition.up,
    ),
  );

  /// Result (depth 1) -> Disease detail (depth 2): forward; Back pops to
  /// the result, wherever that was opened from. After "Show anyway" the
  /// detail is for the best guess, keeping the record's one segment. A
  /// refusal with no guess has no detail, so nothing opens.
  static void openDetail(BuildContext context, ScanRecord record, {Uint8List? photoBytes}) {
    final outcome = record.outcome;
    final diagnosis = switch (outcome) {
      Diagnosis() => outcome,
      Refusal(:final bestGuess) => bestGuess,
    };
    if (diagnosis == null) return;
    Navigator.of(context).push(
      AppRoute<void>(
        builder: (_) => DiseaseDetailScreen(
          diagnosis: diagnosis,
          certainty: record.certainty,
          image: record.image,
          photoBytes: photoBytes,
        ),
        transition: ScreenTransition.forward,
      ),
    );
  }

  /// A saved result -> the live camera: the same screen in a new mode, so
  /// it swaps without a slide.
  static void retakeFromResult(BuildContext context) => Navigator.of(
    context,
  ).pushReplacement(AppRoute<void>(builder: (_) => const CameraScreen(), transition: ScreenTransition.fade));

  /// Home -> History. Both are depth 0, so they swap with a cross-fade and
  /// History takes Home's place rather than stacking on it.
  static void showHistory(BuildContext context) => Navigator.of(
    context,
  ).pushReplacement(AppRoute<void>(builder: (_) => const HistoryScreen(), transition: ScreenTransition.fade));

  /// History -> Home: the same swap back.
  static void showHome(BuildContext context) => Navigator.of(
    context,
  ).pushReplacement(AppRoute<void>(builder: (_) => const HomeScreen(), transition: ScreenTransition.fade));

  /// Home (depth 0) -> Profile (depth 1): forward; Back pops to Home.
  static void openProfile(BuildContext context) => Navigator.of(
    context,
  ).push(AppRoute<void>(builder: (_) => const ProfileScreen(), transition: ScreenTransition.forward));

  /// Home (depth 0) -> Settings (depth 1): forward; Back pops to Home.
  static void openSettings(BuildContext context) => Navigator.of(
    context,
  ).push(AppRoute<void>(builder: (_) => const SettingsScreen(), transition: ScreenTransition.forward));

  /// Profile and Settings are both depth 1, so they swap with a cross-fade
  /// and the new one takes the old one's place: Back from either is Home,
  /// as in the prototype.
  static void settingsFromProfile(BuildContext context) => Navigator.of(
    context,
  ).pushReplacement(AppRoute<void>(builder: (_) => const SettingsScreen(), transition: ScreenTransition.fade));

  /// Settings -> "Edit profile": the same swap the other way.
  static void profileFromSettings(BuildContext context) => Navigator.of(
    context,
  ).pushReplacement(AppRoute<void>(builder: (_) => const ProfileScreen(), transition: ScreenTransition.fade));

  /// Profile (depth 1) -> History (depth 0): back. Home beneath Profile is
  /// swapped for History out of sight, then Profile pops away.
  static void historyFromProfile(BuildContext context) => historyFromCamera(context);

  /// Camera (depth 1) -> History (depth 0): the camera goes down and History
  /// is what it uncovers. The screen under the camera (Home or History) is
  /// swapped for History first, out of sight.
  static void historyFromCamera(BuildContext context) {
    final navigator = Navigator.of(context);
    final camera = ModalRoute.of(context);
    if (camera == null) return;
    navigator.replaceRouteBelow(
      anchorRoute: camera,
      newRoute: AppRoute<void>(builder: (_) => const HistoryScreen(), transition: ScreenTransition.fade),
    );
    navigator.pop();
  }

  /// App -> auth (sign out, delete account): cross-fade.
  static void leaveApp(BuildContext context) => Navigator.of(context).pushAndRemoveUntil(
    AppRoute<void>(builder: (_) => const SignInScreen(), transition: ScreenTransition.fade),
    (_) => false,
  );

  /// Guest Profile -> "Create an account": Sign up, with Sign in beneath it
  /// so Back there leads to Sign in as it does from the auth flow.
  static void leaveAppToSignUp(BuildContext context) {
    final navigator = Navigator.of(context);
    leaveApp(context);
    navigator.push(AppRoute<void>(builder: (_) => const SignUpScreen(), transition: ScreenTransition.fade));
  }

  /// Home (0), Profile (1) or Settings (1) -> "How reliable is this?"
  /// (depth 2): forward; Back pops to wherever it was opened from.
  static void openReliability(BuildContext context) => Navigator.of(
    context,
  ).push(AppRoute<void>(builder: (_) => const ReliabilityScreen(), transition: ScreenTransition.forward));

  /// Settings (depth 1) -> Model info (depth 3): forward; Back pops.
  static void openModelInfo(BuildContext context) => Navigator.of(
    context,
  ).push(AppRoute<void>(builder: (_) => const ModelInfoScreen(), transition: ScreenTransition.forward));
}
