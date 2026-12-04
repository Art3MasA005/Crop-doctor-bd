import 'package:flutter/animation.dart';

abstract final class AppCurves {
  static const ease = Cubic(0.22, 0.8, 0.2, 1.0);
  static const spring = Cubic(0.3, 1.3, 0.45, 1.0);
  static const reveal = Cubic(0.7, 0.0, 0.2, 1.0);
  static const pop = Cubic(0.2, 0.9, 0.25, 1.12);
  static const settle = Cubic(0.2, 0.8, 0.2, 1.0);
  static const soft = Cubic(0.2, 0.7, 0.2, 1.0);
  static const sheen = Cubic(0.45, 0.0, 0.2, 1.0);
  static const sway = Curves.easeInOut;
}

abstract final class AppDurations {
  /// DESIGN.md §motion: "Everything else: 150ms fades".
  static const fade = Duration(milliseconds: 150);
  static const press = Duration(milliseconds: 220);
  static const colorChange = Duration(milliseconds: 300);
  static const screenSlide = Duration(milliseconds: 500);
  static const screenUp = Duration(milliseconds: 550);
  static const screenFade = Duration(milliseconds: 400);
  static const staggerItem = Duration(milliseconds: 620);
  static const staggerBase = Duration(milliseconds: 90);
  static const staggerStep = Duration(milliseconds: 55);
  static const staggerMaxIndex = 10;
  static const sheetRise = Duration(milliseconds: 700);
  static const sheetResize = Duration(milliseconds: 550);
  static const collapse = Duration(milliseconds: 500);
  static const chevron = Duration(milliseconds: 450);
  static const segment = Duration(milliseconds: 550);

  /// Settings' language switch: the indicator slides first, and this long
  /// after the tap the whole screen cross-fades into the new language.
  static const languageSwitchDelay = Duration(milliseconds: 320);
  static const bandFill = Duration(milliseconds: 450);
  static const bandDelay = Duration(milliseconds: 350);
  static const bandStep = Duration(milliseconds: 70);
  static const captureFlash = Duration(milliseconds: 500);
  static const shutterPress = Duration(milliseconds: 160);
  static const scanSweep = Duration(milliseconds: 900);
  static const skeletonPulse = Duration(milliseconds: 900);
  static const analysing = Duration(milliseconds: 1400);
  static const settle = Duration(milliseconds: 750);
  static const toastIn = Duration(milliseconds: 550);
  static const toastHold = Duration(milliseconds: 2600);
  static const toastOut = Duration(milliseconds: 350);
  static const fieldShake = Duration(milliseconds: 420);
  static const submitFake = Duration(milliseconds: 1000);
  static const successHold = Duration(milliseconds: 1500);
  static const languageSwap = Duration(milliseconds: 320);
  static const splashTotal = Duration(milliseconds: 3000);
  static const splashExit = Duration(milliseconds: 550);
}

abstract final class SplashTimeline {
  static const total = Duration(milliseconds: 3000);
  static const reveal = Interval(0.0167, 0.3500, curve: AppCurves.reveal);
  static const markPop = Interval(0.1333, 0.4500, curve: AppCurves.pop);
  static const stem = Interval(0.1500, 0.3333, curve: AppCurves.ease);
  static const leafGrow = Interval(0.1667, 0.4167, curve: AppCurves.settle);
  static const glow = Interval(0.2667, 0.8000, curve: AppCurves.soft);
  static const check = Interval(0.3333, 0.5000, curve: AppCurves.ease);
  static const sheen = Interval(0.5167, 0.8167, curve: AppCurves.sheen);
  static const subtitle = Interval(0.5833, 0.8167, curve: AppCurves.ease);

  static Interval character(int index) {
    final start = (1200 + index * 35) / 3000;
    final end = (1850 + index * 35) / 3000;
    return Interval(start, end.clamp(0.0, 1.0), curve: AppCurves.settle);
  }
}
