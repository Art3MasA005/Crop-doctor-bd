import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../motion/entrance_stagger.dart';
import '../../../providers/language_controller.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../widgets/bottom_pinned_layout.dart';
import 'foliage_header.dart';
import 'grass_footer.dart';

/// The flat auth surface shared by Sign in and Sign up.
///
/// #F7F8F4, no ambient blobs; foliage fixed at the top, grass at the bottom,
/// content in a column with gap 12 whose [footer] is pushed to the bottom.
/// Every item and the footer stagger in. A language change re-mounts the
/// content, so the entrance replays under the cross-fade, as the prototype's
/// re-render does.
class AuthScaffold extends ConsumerWidget {
  const AuthScaffold({super.key, required this.items, required this.footer, this.shortFoliage = false, this.overlay});

  final List<Widget> items;
  final Widget footer;
  final bool shortFoliage;
  final Widget? overlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: AppColors.authBackground,
      body: KeyedSubtree(
        key: ValueKey(language),
        child: Stack(
          children: [
            Positioned(top: 0, left: 0, right: 0, child: FoliageHeader(short: shortFoliage)),
            const Positioned(left: 0, right: 0, bottom: 0, child: GrassFooter()),
            EntranceStagger(
              child: LayoutBuilder(
                builder: (context, viewport) {
                  final insets = EdgeInsets.fromLTRB(
                    AppSpace.screenSide,
                    topInset(context) + AppSpace.contentBelowTop,
                    AppSpace.screenSide,
                    AppSpace.authBottom + padding.bottom,
                  );
                  return SingleChildScrollView(
                    padding: insets,
                    child: BottomPinnedLayout(
                      minHeight: viewport.maxHeight - insets.vertical,
                      gap: AppSpace.authGap,
                      body: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < items.length; i++) ...[
                            if (i > 0) const SizedBox(height: AppSpace.authGap),
                            StaggerItem(index: i, child: items[i]),
                          ],
                        ],
                      ),
                      footer: StaggerItem(index: items.length, child: footer),
                    ),
                  );
                },
              ),
            ),
            if (overlay != null) Positioned.fill(child: overlay!),
          ],
        ),
      ),
    );
  }
}
