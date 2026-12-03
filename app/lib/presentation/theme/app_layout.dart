import 'package:flutter/widgets.dart';

/// Spacing, radius and size tokens from the handoff ("Spacing, radius and
/// size"), in logical pixels on the 390 x 844 design frame.
abstract final class AppSpace {
  static const screenSide = 20.0;

  /// The prototype's `--top`: safe area + 6. Toasts and the camera top row sit
  /// here; screen content starts 6 below it.
  static const topInsetExtra = 6.0;
  static const contentBelowTop = 6.0;

  static const blockGap = 18.0;
  static const authGap = 12.0;
  static const authBottom = 28.0;
  static const bottomWithNav = 124.0;
}

abstract final class AppRadius {
  static const authInput = 16.0;
  static const input = 20.0;
  static const form = 32.0;
  static const kpi = 24.0;
  static const authButton = 16.0;
  static const button = 30.0;
  static const hero = 32.0;

  /// `.lcard`: Settings' lime "How reliable is this?" card.
  static const limeCard = 32.0;
  static const tile = 28.0;
  static const row = 26.0;
  static const sheet = 32.0;
  static const toast = 28.0;
  static const nav = 40.0;
}

abstract final class AppSize {
  static const roundButton = 56.0;
  static const authButtonHeight = 56.0;
  static const buttonHeight = 60.0;
  static const inputHeight = 58.0;
  static const inputBorder = 1.5;
  static const pillMinHeight = 48.0;
  static const linkMinHeight = 44.0;
  static const chipHeight = 60.0;
  static const chipThumb = 44.0;
  static const navHeight = 80.0;
  static const navInset = 14.0;
  static const navItemHeight = 64.0;
  static const toastMinHeight = 52.0;
  static const toastIcon = 36.0;
  static const focusRing = 4.0;
  static const listRowMinHeight = 80.0;
  static const listIcon = 46.0;
  static const profileAvatar = 116.0;
  static const photoBadge = 46.0;
  static const photoActionHeight = 46.0;
}

/// The prototype's `--top` for the current device.
double topInset(BuildContext context) => MediaQuery.paddingOf(context).top + AppSpace.topInsetExtra;
