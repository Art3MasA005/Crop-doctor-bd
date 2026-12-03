import 'package:flutter/painting.dart';

import 'app_colors.dart';

abstract final class AppFonts {
  static const latin = 'Outfit';
  static const bangla = 'Hind Siliguri';
  static const banglaDisplay = 'Baloo Da 2';
  static const uiFallback = [bangla];
  static const nameFallback = [banglaDisplay, bangla];
}

enum AppLanguage { en, bn }

abstract final class AppType {
  static TextStyle _ui(
    double size,
    FontWeight weight,
    double height, {
    Color color = AppColors.ink,
    double tracking = 0,
  }) => TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.uiFallback,
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: tracking * size,
    color: color,
  );

  static TextStyle _name(double size, double height, {double tracking = 0}) => TextStyle(
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.nameFallback,
    fontSize: size,
    fontWeight: FontWeight.w600,
    height: height,
    letterSpacing: tracking * size,
    color: AppColors.ink,
  );

  static TextStyle screenTitle(AppLanguage l) =>
      l == AppLanguage.bn ? _ui(34, FontWeight.w600, 1.38) : _ui(38, FontWeight.w600, 1.05, tracking: -0.02);
  static TextStyle authTitle(AppLanguage l) =>
      l == AppLanguage.bn ? _ui(34, FontWeight.w600, 1.38) : _ui(34, FontWeight.w600, 1.05, tracking: -0.02);
  static TextStyle diseaseXl(AppLanguage l) => l == AppLanguage.bn ? _name(32, 1.38) : _name(36, 1.05, tracking: -0.02);
  static TextStyle diseaseLg(AppLanguage l) => l == AppLanguage.bn ? _name(30, 1.38) : _name(30, 1.15, tracking: -0.02);
  static TextStyle diseaseMd(AppLanguage l) => l == AppLanguage.bn ? _name(21, 1.38) : _name(21, 1.15, tracking: -0.01);
  static TextStyle sectionTitle(AppLanguage l) => _ui(22, FontWeight.w600, l == AppLanguage.bn ? 1.38 : 1.2);
  static TextStyle sheetTitle(AppLanguage l) => _ui(22, FontWeight.w600, l == AppLanguage.bn ? 1.38 : 1.25);
  static TextStyle uncertainTitle(AppLanguage l) =>
      l == AppLanguage.bn ? _ui(25, FontWeight.w600, 1.38) : _ui(25, FontWeight.w600, 1.15, tracking: -0.01);
  // Prototype CSS: `.hn` keeps line-height 1.25 in Bangla (it is not a `.pair`).
  static TextStyle greeting(AppLanguage l) => _ui(19, FontWeight.w600, 1.25);
  static TextStyle value(AppLanguage l) => _ui(17, FontWeight.w600, l == AppLanguage.bn ? 1.55 : 1.25);
  static TextStyle button(AppLanguage l) => _ui(17, FontWeight.w600, l == AppLanguage.bn ? 1.55 : 1.2);
  // Bangla 1.55, not the table's 1.65: one-language screens render body text
  // through `[data-lang=bn] .pair .en { line-height: 1.55 }` (screens/31, 32).
  static TextStyle body(AppLanguage l) => _ui(17, FontWeight.w400, l == AppLanguage.bn ? 1.55 : 1.45);
  static TextStyle bodySoft(AppLanguage l) =>
      _ui(16, FontWeight.w400, l == AppLanguage.bn ? 1.55 : 1.45, color: AppColors.inkSoft);
  static TextStyle chip(AppLanguage l) => _ui(15, FontWeight.w500, l == AppLanguage.bn ? 1.55 : 1.2);
  // Prototype CSS: `.fld label` is 1.3 in both languages; 1.55 put the Bangla
  // form ~10 px below screens/31-bn-signin.jpg.
  static TextStyle fieldLabel(AppLanguage l) => _ui(15, FontWeight.w600, 1.3);
  static final TextStyle input = _ui(17, FontWeight.w500, 1.2);
  static TextStyle caption(AppLanguage l) =>
      _ui(l == AppLanguage.bn ? 15 : 14, FontWeight.w500, l == AppLanguage.bn ? 1.55 : 1.3, color: AppColors.inkSoft);
  static TextStyle navLabel(AppLanguage l) =>
      _ui(l == AppLanguage.bn ? 15 : 13, FontWeight.w500, l == AppLanguage.bn ? 1.3 : 1.15);
  static final TextStyle kpi = _ui(
    28,
    FontWeight.w700,
    1.1,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
  static final TextStyle splashName = _ui(32, FontWeight.w600, 1.2, tracking: -0.015);

  /// Tagline under the splash wordmark, in the current language.
  static TextStyle splashTagline(AppLanguage l) =>
      _ui(l == AppLanguage.bn ? 17 : 16, FontWeight.w500, 1.4, color: AppColors.onLime);

  // ---------------------------------------------------------------------------
  // Additions beyond the handoff's drop-in file, read from the prototype CSS.
  // Bangla never drops below 15 and is never italic (acceptance checklist).
  // In the prototype, Bangla runs inside .lbl, .meta and .certline switch to
  // ink; that is kept here.
  // ---------------------------------------------------------------------------

  static bool _bn(AppLanguage l) => l == AppLanguage.bn;

  /// `.pre`: the +880 prefix inside the phone field.
  static final TextStyle phonePrefix = _ui(17, FontWeight.w600, 1.6);

  /// `.inp input::placeholder`.
  static final TextStyle inputPlaceholder = _ui(17, FontWeight.w400, 1.2, color: AppColors.placeholder);

  /// `.tlink`: underlined text button ("Forgot password?", footer links).
  static TextStyle textLink(AppLanguage l) => _ui(
    15,
    FontWeight.w600,
    1.5,
  ).copyWith(decoration: TextDecoration.underline, decorationThickness: 1.5, decorationColor: AppColors.ink);

  /// `.foot`: "New to Crop Doctor?" before the link.
  static TextStyle footnote(AppLanguage l) => _ui(15, FontWeight.w400, 1.5, color: AppColors.inkSoft);

  /// `.or` divider label.
  static TextStyle dividerLabel(AppLanguage l) => _ui(_bn(l) ? 15 : 14, FontWeight.w400, 1.5, color: AppColors.inkSoft);

  /// `.msg`: field error below an input.
  static TextStyle fieldError(AppLanguage l) => _ui(_bn(l) ? 15 : 14, FontWeight.w500, 1.35, color: AppColors.disease);

  /// `.mlabel`: password strength word.
  static TextStyle meterLabel(AppLanguage l) => _ui(_bn(l) ? 15 : 14, FontWeight.w500, 1.5, color: AppColors.inkSoft);

  /// `.chk`: terms checkbox label.
  static TextStyle checkboxLabel(AppLanguage l) => _ui(15, FontWeight.w400, 1.45);

  /// `.langpill`, `.link` ("See all"): 600 15 ink.
  static TextStyle pillLabel(AppLanguage l) => _ui(15, FontWeight.w600, _bn(l) ? 1.55 : 1.25);

  /// `.toast`.
  static TextStyle toast(AppLanguage l) => _ui(15, FontWeight.w600, 1.35);

  /// `.av`: avatar initial at 42% of the avatar size, weight 700.
  static TextStyle avatarInitial(double avatarSize) => _ui((avatarSize * 0.42).roundToDouble(), FontWeight.w700, 1.0);

  /// `.hs`: line under the greeting.
  static TextStyle greetingSub(AppLanguage l) => _ui(_bn(l) ? 15 : 14, FontWeight.w400, 1.35, color: AppColors.inkSoft);

  /// `.sub`: crop name under a disease name. Italic in English only.
  static TextStyle cropSubtitle(AppLanguage l, {Color color = AppColors.inkSoft}) => _bn(l)
      ? TextStyle(fontFamily: AppFonts.bangla, fontSize: 16, fontWeight: FontWeight.w400, height: 1.4, color: color)
      : _ui(17, FontWeight.w400, 1.4, color: color).copyWith(fontStyle: FontStyle.italic);

  /// `.lcard .sub`: the line under the title on Settings' lime card.
  /// Upright in both languages, unlike the crop subtitle. Outfit first in
  /// Bangla too: its narrower space is what matches the handoff's wrapping.
  static TextStyle limeCardBody(AppLanguage l) =>
      _ui(16, FontWeight.w400, _bn(l) ? 1.55 : 1.4, color: AppColors.onLime);

  /// A `.lbl` that sits inline in the prototype (the number under the name
  /// on Settings' account card) takes the page's 16/1.5 line box, which
  /// sets it further from the line above than a block label.
  static const inlineLabelStrut = StrutStyle(fontFamily: AppFonts.latin, fontSize: 16, height: 1.5);

  /// `.lbl`: small label under a value ("Scanned").
  static TextStyle label(AppLanguage l) =>
      _bn(l) ? _ui(15, FontWeight.w400, 1.3) : _ui(14, FontWeight.w400, 1.3, color: AppColors.inkSoft);

  /// `.meta`: "Tomato · 30 Nov" under a row's band.
  static TextStyle meta(AppLanguage l) => label(l);

  /// `.certline`: words next to a small certainty band.
  static TextStyle certLine(AppLanguage l) => _ui(_bn(l) ? 15 : 14, FontWeight.w500, 1.3);

  /// `.name.ui`: a heading set like a disease name but in the UI face
  /// ("How reliable is this?", refusal titles in rows).
  static TextStyle uiTitleMd(AppLanguage l) =>
      _bn(l) ? _ui(21, FontWeight.w600, 1.38) : _ui(21, FontWeight.w600, 1.15, tracking: -0.01);

  /// `.name.lg` in the UI face, for a refused scan on the hero card.
  static TextStyle uiTitleLg(AppLanguage l) =>
      _bn(l) ? _ui(30, FontWeight.w600, 1.38) : _ui(30, FontWeight.w600, 1.15, tracking: -0.02);

  /// `.nv.on`: selected nav label.
  static TextStyle navLabelSelected(AppLanguage l) => navLabel(l).copyWith(fontWeight: FontWeight.w600);

  /// `.nv`: unselected nav label, ink soft.
  static TextStyle navLabelIdle(AppLanguage l) => navLabel(l).copyWith(color: AppColors.inkSoft);

  /// `.scanbtn` label.
  static TextStyle scanLabel(AppLanguage l) => _ui(17, FontWeight.w600, _bn(l) ? 1.55 : 1.15);

  /// `.caption`: "Fill the frame with one leaf" over the camera preview.
  static TextStyle cameraCaption(AppLanguage l) => _ui(15, FontWeight.w600, _bn(l) ? 1.55 : 1.3);

  /// `.cpill`: the crop in the camera's top row.
  static TextStyle cropPill(AppLanguage l) => _ui(15, FontWeight.w600, 1.25);

  /// `.status`: "Disease found" / "Healthy leaf" chip on a result.
  static TextStyle statusChip(AppLanguage l, Color color) => _ui(_bn(l) ? 15 : 14, FontWeight.w600, 1.3, color: color);

  /// `.plbl`: small label inside a result pill ("Certainty", "What to do").
  /// Bangla runs switch to ink, as on Home's labels.
  static TextStyle pillCaption(AppLanguage l, {Color color = AppColors.inkSoft}) =>
      _ui(_bn(l) ? 15 : 14, FontWeight.w500, 1.3, color: _bn(l) ? AppColors.ink : color);

  /// `.pval`: the value line of a result pill.
  static TextStyle pillValue(AppLanguage l) => _ui(_bn(l) ? 15 : 16, FontWeight.w600, _bn(l) ? 1.55 : 1.35);

  /// `.note`: caution note on a result ("The app is not sure about this").
  static TextStyle note(AppLanguage l) => _ui(16, FontWeight.w600, _bn(l) ? 1.55 : 1.35);

  /// `.alt .name`: an alternative's name, set like a disease name.
  static TextStyle altName(AppLanguage l) => _bn(l) ? _name(17, 1.38) : _name(17, 1.15, tracking: -0.01);

  /// `.tiny`: "To retake:".
  static TextStyle tiny(AppLanguage l) =>
      _ui(_bn(l) ? 15 : 14, FontWeight.w500, _bn(l) ? 1.55 : 1.3, color: AppColors.inkSoft);

  /// `.num`: the step number in a tip.
  static final TextStyle tipNumber = _ui(17, FontWeight.w600, 1.2);

  /// `.cg`: crop name in the "only these four crops" grid.
  static TextStyle cropGridLabel(AppLanguage l) => _ui(15, FontWeight.w500, _bn(l) ? 1.55 : 1.2);

  /// `.seg` label: "Organic" / "Chemical", "English" / "বাংলা".
  static TextStyle segment(AppLanguage l, Color color) => _ui(16, FontWeight.w600, _bn(l) ? 1.55 : 1.2, color: color);

  /// `.ph`: the "Not verified yet" placeholder in a detail section.
  static TextStyle placeholder(AppLanguage l) => _ui(16, FontWeight.w500, _bn(l) ? 1.55 : 1.4);

  /// `.src`: "Source: not added yet". Bangla runs switch to ink, as on the
  /// other small labels.
  static TextStyle sourceLine(AppLanguage l) =>
      _bn(l) ? _ui(15, FontWeight.w400, 1.4) : _ui(14, FontWeight.w400, 1.4, color: AppColors.inkSoft);

  /// `.side`: "Gallery" and "History" under their circles.
  static TextStyle sideLabel(AppLanguage l) =>
      _ui(_bn(l) ? 15 : 13, FontWeight.w500, _bn(l) ? 1.55 : 1.2, color: AppColors.inkSoft);

  /// `.pname`: the name on Profile, 30/600, tracking -0.02.
  static final TextStyle profileName = _ui(30, FontWeight.w600, 1.2, tracking: -0.02);

  /// `.pmeta`: "01811-223344 · Rangpur" under the name.
  /// No line-height of its own, so the page's 1.5 in both languages.
  static TextStyle profileMeta(AppLanguage l) => _ui(15, FontWeight.w400, 1.5, color: AppColors.inkSoft);

  /// `.ftitle`: "Personal details", 19/600.
  /// A `.pair`: the page's 1.5 in English, 1.55 in Bangla.
  static TextStyle formTitle(AppLanguage l) => _ui(19, FontWeight.w600, _bn(l) ? 1.55 : 1.5);

  /// `.kpi span`: the label under a Profile count; 15 in Bangla.
  static TextStyle kpiLabel(AppLanguage l) => _ui(_bn(l) ? 15 : 14, FontWeight.w400, 1.3, color: AppColors.inkSoft);

  // Reliability and Model info.

  /// `.tag`: a split name ("test_field") or a photo count, on a pill chip.
  static TextStyle splitTag(AppLanguage l) => _ui(_bn(l) ? 15 : 14, FontWeight.w400, 1.3, color: AppColors.inkSoft);

  /// `.nm2`: "Not measured yet" where a number would be.
  static TextStyle notMeasured(AppLanguage l) => _bn(l)
      ? _ui(16, FontWeight.w600, 1.55, color: AppColors.inkSoft)
      : _ui(17, FontWeight.w600, 1.3, color: AppColors.inkSoft);

  /// `dt`: a Model info row's term.
  static TextStyle infoTerm(AppLanguage l) => _ui(15, FontWeight.w500, _bn(l) ? 1.55 : 1.3, color: AppColors.inkSoft);

  /// `dd`: a Model info value, or a measured rate on a Reliability row.
  static TextStyle figure(AppLanguage l) =>
      _ui(17, FontWeight.w600, _bn(l) ? 1.55 : 1.3).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
