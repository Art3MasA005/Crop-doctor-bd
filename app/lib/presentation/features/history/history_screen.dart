import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../widgets/round_icon_button.dart';
import '../home/widgets/scan_row_card.dart';
import 'state/history_filter.dart';
import 'widgets/crop_filter_row.dart';
import 'widgets/no_scans_for_crop_card.dart';

/// Every saved scan, newest first, filterable by crop. Sits beside Home
/// (both depth 0): Back, the Home tab and the system back all return there.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  /// Back button, title and the filter row come before the list.
  static const _listIndex = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(scanHistoryProvider).valueOrNull;
    final filter = ref.watch(historyFilterProvider);
    final l10n = context.l10n;

    final items = <(Widget, bool)>[
      (
        Align(
          alignment: Alignment.centerLeft,
          child: RoundIconButton(
            glyph: LineGlyph.back,
            semanticLabel: l10n.back,
            onPressed: () => AppNavigator.showHome(context),
          ),
        ),
        true,
      ),
      (Semantics(header: true, child: Text(l10n.historyTitle, style: AppType.screenTitle(context.appLanguage))), true),
      if (records != null && records.isEmpty)
        (EmptyScansCard(glyph: LineGlyph.clock, body: l10n.historyEmptyBody), true),
      if (records != null && records.isNotEmpty) ...[
        (const CropFilterRow(), false),
        (_list(context, records, filter), true),
      ],
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : AppNavigator.showHome(context),
      child: ColoredBox(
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
                      _staggered(i, items[i]),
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
                current: NavDestination.history,
                onHome: () => AppNavigator.showHome(context),
                onScan: () => AppNavigator.openCamera(context),
                onHistory: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The list staggers its own rows, so it is not wrapped as one item.
  static Widget _staggered(int index, (Widget, bool) item) {
    final (child, padded) = item;
    final sided = padded
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenSide),
            child: child,
          )
        : child;
    return index == _listIndex ? sided : StaggerItem(index: index, child: sided);
  }

  /// `.hlist`, gap 18. Rows continue the screen's numbering on entrance; a
  /// new filter restaggers them from zero.
  static Widget _list(BuildContext context, List<ScanRecord> records, HistoryFilterState filter) {
    final shown = records.where((record) => filter.shows(record.crop)).toList();
    final base = filter.changed ? 0 : _listIndex;
    final rows = shown.isEmpty
        ? [const StaggerItem(index: 0, child: NoScansForCropCard())]
        : [
            for (var i = 0; i < shown.length; i++)
              StaggerItem(
                index: base + i,
                child: ScanRowCard(record: shown[i], onTap: () => AppNavigator.openResult(context, shown[i])),
              ),
          ];
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[if (i > 0) const SizedBox(height: AppSpace.blockGap), rows[i]],
      ],
    );
    return filter.changed ? EntranceStagger(key: ValueKey(filter.crop), child: list) : list;
  }
}
