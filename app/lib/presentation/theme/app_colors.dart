import 'package:flutter/painting.dart';

abstract final class AppColors {
  static const page = Color(0xFFE3E8DE);
  static const background = Color(0xFFF4F5F0);
  static const authBackground = Color(0xFFF7F8F4);
  static const card = Color(0xFFFFFFFF);
  static const ink = Color(0xFF16201A);
  static const inkSoft = Color(0xFF4A5650);
  static const onLime = Color(0xFF2E3A17);
  static const line = Color(0xFFDFE4DA);
  static const pill = Color(0xFFECEFE7);
  static const track = Color(0xFFD0D7CB);
  static const handle = Color(0xFFB9C1B4);
  static const dashed = Color(0xFF95A190);
  static const placeholder = Color(0xFF7A857D);
  static const authBorder = Color(0xFFD9DED3);
  static const authOutline = Color(0xFFCDD3C7);
  static const focusRing = Color(0xFF0B6E8F);

  static const lime = Color(0xFFD6F04A);
  static const limeLight = Color(0xFFE6F87A);
  static const limeDeep = Color(0xFFCBE63C);

  /// Flat colour the app opens on: the Android launch window
  /// (res/values/colors.xml `splash_launch`) and the splash's first frame.
  static const splashLaunch = lime;
  static const splashLimeTop = Color(0xFFDCF353);
  static const splashLimeBottom = Color(0xFFC3DF2F);
  static const splashHighlight = Color(0xFFECFB9C);

  static const darkTop = Color(0xFF2C3A31);
  static const darkBottom = Color(0xFF121A15);

  static const healthy = Color(0xFF1E6F30);
  static const healthyTint = Color(0xFFE3F1E5);
  static const caution = Color(0xFFB26A00);
  static const cautionTint = Color(0xFFFFF1DA);
  static const cautionSurface = Color(0xFFFFF9EF);
  static const disease = Color(0xFFB3261E);
  static const diseaseTint = Color(0xFFFBE9E7);

  static const glassFill = Color(0x8FFFFFFF);
  static const glassBorder = Color(0xD9FFFFFF);
  static const glassHighlight = Color(0xF2FFFFFF);
  static const glassShadow = Color(0x731C3018);
  static const limeShadow = Color(0x996E8C0A);
  static const darkShadow = Color(0x99121A15);

  static const leafDeep = [Color(0xFF3F8A43), Color(0xFF2A6230)];
  static const leafMid = [Color(0xFF5FA54A), Color(0xFF428C3C)];
  static const leafSoft = [Color(0xFF8CC35A), Color(0xFF6CA846)];
  static const leafLime = [Color(0xFFDDF35C), Color(0xFFBFDB33)];
  static const leafPale = [Color(0xFFE9F1DB), Color(0xFFDFEACD)];
  static const leafMist = [Color(0xFFF0F5E6), Color(0xFFE6EFD8)];

  // ---------------------------------------------------------------------------
  // Additions beyond the handoff's drop-in file. Every value below is copied
  // from the prototype CSS (DESIGN_HANDOFF.html, appendix) so that no raw hex
  // lives anywhere else. CSS alpha a becomes the byte round(a * 255).
  // ---------------------------------------------------------------------------

  static const white = Color(0xFFFFFFFF);
  static const clearWhite = Color(0x00FFFFFF);

  /// [background] at alpha 0, where a scrim fades out.
  static const backgroundClear = Color(0x00F4F5F0);

  /// Glass fill: 135deg white .65 -> .12 at 55% -> .32, over [glassFill].
  static const glassSheenStart = Color(0xA6FFFFFF);
  static const glassSheenMid = Color(0x1FFFFFFF);
  static const glassSheenEnd = Color(0x52FFFFFF);

  /// Lime glass: 135deg white .6 -> 0 at 55%, over lime at .9.
  static const limeGlassFill = Color(0xE6D6F04A);
  static const limeGlassSheen = Color(0x99FFFFFF);
  static const limeGlassBorder = Color(0xBFFFFFFF);
  static const limeGlassHighlight = Color(0xE6FFFFFF);

  /// Dark surface inner top highlight, white .18.
  static const darkHighlight = Color(0x2EFFFFFF);

  /// Small white circles holding an icon (tile icon, pill icon), white .85.
  static const iconWell = Color(0xD9FFFFFF);

  /// Ambient background blobs.
  static const ambientLime = Color(0xCCD6F04A);
  static const ambientMint = Color(0x806EC8AA);
  static const ambientSky = Color(0x738CBEF0);

  /// rgba(22,32,26,.16): "or" divider lines and the +880 prefix divider.
  static const inkHairline = Color(0x2916201A);

  /// Input focus and error rings.
  static const authFocusRing = Color(0x8CD6F04A);
  static const authErrorRing = Color(0x1AB3261E);

  /// In-app inputs (`.inp`, Profile): white .78 fill, ink .16 border
  /// ([inkHairline]), lime .6 focus ring, red .12 error ring.
  static const inputFill = Color(0xC7FFFFFF);
  static const inputFocusRing = Color(0x99D6F04A);
  static const inputErrorRing = Color(0x1FB3261E);

  /// Destructive outline button fill (`.btn.danger`): white .75.
  static const dangerButtonFill = Color(0xBFFFFFFF);

  /// Avatar: 3 px white ring and soft shadow; guest avatar glass.
  static const avatarRing = Color(0xF2FFFFFF);
  static const avatarShadow = Color(0x8C1C3018);
  static const guestAvatarTop = Color(0xCCFFFFFF);
  static const guestAvatarBottom = Color(0x66FFFFFF);

  /// Leaf cut-out drop shadow on cards.
  static const cutoutShadow = Color(0x38283C14);

  /// Splash glow and sheen.
  static const splashGlowCore = Color(0xCCFFFFFF);
  static const splashGlowMid = Color(0x59FFFFFF);
  static const splashSheen = Color(0x8CFFFFFF);

  /// Auth foliage: sun wash and leaf veins.
  static const foliageSun = Color(0xD9E4F870);
  static const foliageSunEdge = Color(0x00E4F870);
  static const leafVeinMain = Color(0x52FFFFFF);
  static const leafVeinSide = Color(0x2EFFFFFF);

  /// Auth grass blades.
  static const grassA = Color(0xFFDCE8C8);
  static const grassB = Color(0xFFCFE2B6);
  static const grassC = Color(0xFFE3EDD3);
  static const grassD = Color(0xFFD5E5BF);

  /// "Account created" overlay scrim: background at .75.
  static const successScrim = Color(0xBFF4F5F0);

  /// Bottom-sheet scrim: ink at .32.
  static const sheetScrim = Color(0x5216201A);

  /// Confirm-sheet surface: white .88.
  static const confirmSheet = Color(0xE0FFFFFF);

  /// Camera and result sheet (`.sheet`): 180deg white .62 -> .45, top
  /// border white .9, inner highlight white .95, shadow rgba(20,40,20,.4).
  static const sheetTop = Color(0x9EFFFFFF);
  static const sheetBottom = Color(0x73FFFFFF);
  static const sheetBorder = Color(0xE6FFFFFF);
  static const sheetShadow = Color(0x66142814);

  /// Result and uncertain sheets (`.sheet.res`): white .82 -> #F8FAF5 at
  /// .74, more opaque than the camera's because they carry reading text.
  static const resultSheetTop = Color(0xD1FFFFFF);
  static const resultSheetBottom = Color(0xBDF8FAF5);

  /// Disease detail body (`.dbody`): background at .7 over a blur, so the
  /// hero shows softly through its rounded top.
  static const detailBody = Color(0xB3F4F5F0);

  /// Pills inside a sheet: white .55, border white .9, highlight white.
  static const sheetPillFill = Color(0x8CFFFFFF);

  /// Unselected crop chip inside the camera sheet: white .45, border .8.
  static const sheetChipFill = Color(0x73FFFFFF);
  static const sheetChipBorder = Color(0xCCFFFFFF);

  /// Viewfinder brackets: white stroke over ink .45; scan line outline ink .55.
  static const bracketShade = Color(0x7316201A);
  static const scanLineOutline = Color(0x8C16201A);

  /// Capture flash: white starting at .9.
  static const captureFlash = Color(0xE6FFFFFF);

  /// "Camera is off" panel: 160deg #EEF4E2 -> #DDE9D3 at 60% -> #E8EEF5.
  static const noCameraTop = Color(0xFFEEF4E2);
  static const noCameraMid = Color(0xFFDDE9D3);
  static const noCameraEnd = Color(0xFFE8EEF5);
}
