import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_version.dart';
import '../../../domain/entities/app_user.dart';
import '../../../domain/entities/session.dart';
import '../../l10n/app_language.dart';
import '../../motion/entrance_stagger.dart';
import '../../navigation/app_navigator.dart';
import '../../providers/session_controller.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import '../../theme/app_typography.dart';
import '../../widgets/ambient_background.dart';
import '../../widgets/line_icon.dart';
import '../../widgets/list_card.dart';
import '../../widgets/round_icon_button.dart';
import 'widgets/language_card.dart';
import 'widgets/reliability_card.dart';
import 'widgets/settings_account_card.dart';

/// Settings (depth 1): account, "How reliable is this?", language, then
/// Model info and About. Back always returns to Home.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const _bottom = 40.0;

  /// "Sign in" ends the guest session while this screen fades out; it keeps
  /// the layout it had instead of flashing another.
  AppUser? _shown;

  Future<void> _signIn() async {
    await ref.read(sessionProvider.notifier).signOut();
    if (mounted) AppNavigator.leaveApp(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    switch (ref.watch(sessionProvider).valueOrNull) {
      case SignedIn(:final user):
        _shown = user;
      case GuestSession():
        _shown = null;
      case SignedOut() || null:
        break;
    }

    final items = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: RoundIconButton(
          glyph: LineGlyph.back,
          semanticLabel: l10n.back,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      Semantics(header: true, child: Text(l10n.settings, style: AppType.screenTitle(lang))),
      SettingsAccountCard(
        user: _shown,
        onEditProfile: () => AppNavigator.profileFromSettings(context),
        onSignIn: _signIn,
      ),
      ReliabilityCard(onTap: () => AppNavigator.openReliability(context)),
      const LanguageCard(),
      ListCard(
        rows: [
          ListRow(glyph: LineGlyph.chip, title: l10n.modelInfo, subtitle: l10n.advanced, onTap: () => AppNavigator.openModelInfo(context)),
          ListRow(
            glyph: LineGlyph.info,
            title: l10n.about,
            subtitle: l10n.aboutVersion(localizedDigits(context, appVersion)),
          ),
        ],
      ),
    ];

    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        children: [
          const Positioned.fill(child: AmbientBackground()),
          EntranceStagger(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpace.screenSide,
                topInset(context) + AppSpace.contentBelowTop,
                AppSpace.screenSide,
                _bottom + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpace.blockGap),
                    StaggerItem(index: i, child: items[i]),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
