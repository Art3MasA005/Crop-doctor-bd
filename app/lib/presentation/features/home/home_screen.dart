import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/crop.dart';
import '../../../domain/entities/scan_record.dart';
import '../../l10n/app_language.dart';
import '../../motion/entrance_stagger.dart';
import '../../navigation/app_navigator.dart';
import '../../providers/home_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import '../../theme/app_typography.dart';
import '../../widgets/ambient_background.dart';
import '../../widgets/empty_scans_card.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../widgets/line_icon.dart';
import 'home_scan_cards.dart';
import 'widgets/crop_chip_row.dart';
import 'widgets/home_header.dart';

/// Home: greeting, "Which crop today?", crop chips, then either the latest
/// scans or the first-launch empty card, with the floating nav on top.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// The Home nav item on Home itself: press feedback, nowhere to go.
  static void _notBuiltYet() {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(scanHistoryProvider).valueOrNull;
    final l10n = context.l10n;

    final items = <(Widget, bool)>[
      (
        HomeHeader(
          onOpenProfile: () => AppNavigator.openProfile(context),
          onOpenSettings: () => AppNavigator.openSettings(context),
        ),
        true,
      ),
      (
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Semantics(header: true, child: Text(l10n.homeTitle, style: AppType.screenTitle(context.appLanguage))),
        ),
        true,
      ),
      (CropChipRow(onCropChosen: (Crop? _) => AppNavigator.openCamera(context)), false),
      if (records != null && records.isEmpty) (EmptyScansCard(glyph: LineGlyph.leaf, body: l10n.noScansBody), true),
      if (records != null && records.isNotEmpty)
        for (final card in homeScanCards(
          context,
          records,
          onOpenScan: (ScanRecord record) => AppNavigator.openResult(context, record),
          onReliability: () => AppNavigator.openReliability(context),
          onSeeAll: () => AppNavigator.showHistory(context),
        ))
          (card, true),
    ];

    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        children: [
          const Positioned.fill(child: AmbientBackground()),
          EntranceStagger(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: topInset(context) + AppSpace.contentBelowTop,
                bottom: AppSpace.bottomWithNav + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpace.blockGap),
                    StaggerItem(
                      index: i,
                      child: items[i].$2
                          ? Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenSide),
                              child: items[i].$1,
                            )
                          : items[i].$1,
                    ),
                  ],
                ],
              ),
            ),
          ),
          Positioned(
            left: AppSize.navInset,
            right: AppSize.navInset,
            bottom: AppSize.navInset + MediaQuery.paddingOf(context).bottom,
            child: FloatingNavBar(
              current: NavDestination.home,
              onHome: _notBuiltYet,
              onScan: () => AppNavigator.openCamera(context),
              onHistory: () => AppNavigator.showHistory(context),
            ),
          ),
        ],
      ),
    );
  }
}
