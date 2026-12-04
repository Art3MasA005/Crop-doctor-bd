import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_language.dart';
import '../../../providers/attention_providers.dart';
import '../../../providers/dependencies.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/round_icon_button.dart';
import '../../../widgets/surface.dart';

/// The result photo's top-right toggle (DESIGN.md S2, "Grad-CAM toggle"),
/// and while it is on, one line saying what the spotlight means -- or that it
/// is still working, or could not be drawn. Nothing when the build has no
/// Grad-CAM model.
class AttentionControls extends ConsumerWidget {
  const AttentionControls({super.key, required this.request, required this.on, required this.onToggle});

  final AttentionRequest request;
  final bool on;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(explainerLoaderProvider) == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        RoundIconButton(
          glyph: LineGlyph.eye,
          semanticLabel: on ? l10n.attentionHide : l10n.attentionShow,
          active: on,
          onPressed: onToggle,
        ),
        if (on) ...[const SizedBox(height: 10), _Caption(request: request)],
      ],
    );
  }
}

class _Caption extends ConsumerWidget {
  const _Caption({required this.request});

  final AttentionRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = ref
        .watch(attentionMapProvider(request))
        .when(
          data: (map) => map.isFlat ? l10n.attentionNothing : l10n.attentionShown,
          error: (_, _) => l10n.attentionFailed,
          loading: () => l10n.attentionLoading,
        );
    return Semantics(
      liveRegion: true,
      child: Surface(
        recipe: AppSurfaces.glass,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(text, style: AppType.chip(context.appLanguage), textAlign: TextAlign.end),
      ),
    );
  }
}
