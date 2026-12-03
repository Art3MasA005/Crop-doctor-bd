import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_language.dart';
import '../../../providers/session_controller.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/avatar.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/round_icon_button.dart';

/// Avatar and greeting on the left (opens Profile), Settings on the right.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key, required this.onOpenProfile, required this.onOpenSettings});

  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSettings;

  static const avatarSize = 52.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final user = ref.watch(currentUserProvider);
    final greeting = user == null
        ? l10n.greetingGuest
        : l10n.greetingUser(user.firstName.isEmpty ? l10n.greetingNameFallback : user.firstName);
    final subtitle = user == null ? l10n.greetingGuestSubtitle : l10n.greetingWelcomeBack;
    // `.topbar`: space-between, so Settings sits at the far right.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // `.me`: min-height 58, padding 3 16 3 3, at most the row minus 68.
        Flexible(
          child: Pressable(
            onTap: onOpenProfile,
            semanticLabel: '${l10n.openProfile}. $greeting',
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(3, 3, 16, 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Avatar(user: user, size: avatarSize),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(greeting, style: AppType.greeting(lang), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(subtitle, style: AppType.greetingSub(lang)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        RoundIconButton(glyph: LineGlyph.gear, semanticLabel: l10n.settings, onPressed: onOpenSettings),
      ],
    );
  }
}
