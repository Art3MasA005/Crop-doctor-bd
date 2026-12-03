import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../presentation/features/splash/splash_screen.dart';
import '../presentation/l10n/app_language.dart';
import '../presentation/navigation/app_route.dart';
import '../presentation/providers/language_controller.dart';
import '../presentation/theme/app_colors.dart';
import '../presentation/theme/app_typography.dart';
import '../presentation/widgets/screen_cross_fade.dart';
import '../presentation/widgets/toast/toast_host.dart';

class CropDoctorApp extends ConsumerWidget {
  const CropDoctorApp({super.key});

  /// Transparent bars with dark icons: the splash lime and the auth foliage
  /// run behind the status bar, as in every design screenshot.
  static const _systemBars = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appNameLatin,
      debugShowCheckedModeBanner: false,
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: _theme,
      // MaterialApp only builds a Navigator when it has a route source; every
      // later screen is pushed with an explicit AppRoute by AppNavigator.
      onGenerateRoute: (_) => _splashRoute(),
      onGenerateInitialRoutes: (_) => [_splashRoute()],
      builder: (context, navigator) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: _systemBars,
        // CSS splits line-height evenly above and below the glyphs; Flutter's
        // default puts it in proportion to ascent and descent. Matching CSS
        // keeps every text block where the screenshots have it.
        child: DefaultTextHeightBehavior(
          textHeightBehavior: const TextHeightBehavior(leadingDistribution: TextLeadingDistribution.even),
          // Gives every screen (Splash and Home have no Scaffold) the theme's
          // default text style and a Material ancestor, without painting.
          child: Material(
            type: MaterialType.transparency,
            child: ToastHost(child: ScreenCrossFade(child: navigator!)),
          ),
        ),
      ),
    );
  }

  static Route<void> _splashRoute() =>
      AppRoute<void>(builder: (_) => const SplashScreen(), transition: ScreenTransition.none);

  static final _theme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: AppFonts.latin,
    fontFamilyFallback: AppFonts.uiFallback,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.lime, primary: AppColors.ink, surface: AppColors.background),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.ink,
      selectionColor: AppColors.authFocusRing,
      selectionHandleColor: AppColors.ink,
    ),
  );
}
