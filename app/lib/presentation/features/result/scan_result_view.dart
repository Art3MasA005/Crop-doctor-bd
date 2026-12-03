import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../../domain/entities/crop.dart';
import '../../../domain/entities/scan_record.dart';
import '../../l10n/app_language.dart';
import '../../l10n/labels.dart';
import '../../motion/sheet_entrance.dart';
import '../../theme/app_layout.dart';
import '../../theme/app_motion.dart';
import '../../widgets/line_icon.dart';
import '../../widgets/round_icon_button.dart';
import 'widgets/diagnosis_sheet.dart';
import 'widgets/result_photo.dart';
import 'widgets/uncertain_sheet.dart';

/// A scan's result: the photo at the top, Back, and the result or uncertain
/// sheet rising from the bottom.
///
/// Used in place by the camera screen right after a photo is checked, and as
/// its own screen for a scan opened from Home.
class ScanResultView extends StatefulWidget {
  const ScanResultView({
    super.key,
    required this.record,
    required this.onBack,
    required this.onRetake,
    required this.onHome,
    required this.onDetails,
    this.chosenCrop,
    this.photoBytes,
  });

  final ScanRecord record;

  /// The crop picked before the photo, for the mismatch note. Null for Auto
  /// and for scans opened from History or Home.
  final Crop? chosenCrop;
  final Uint8List? photoBytes;
  final VoidCallback onBack;
  final VoidCallback onRetake;
  final VoidCallback onHome;
  final VoidCallback onDetails;

  /// The sheet covers 64% of the screen; expanded, everything below the
  /// top row plus 68.
  static const sheetFraction = 0.64;
  static const _expandedGap = 68.0;

  @override
  State<ScanResultView> createState() => _ScanResultViewState();
}

class _ScanResultViewState extends State<ScanResultView> with SingleTickerProviderStateMixin {
  late final _expand = AnimationController(vsync: this, duration: AppDurations.sheetResize);
  late final _expandCurve = CurvedAnimation(parent: _expand, curve: AppCurves.ease);
  bool _othersOpen = false;
  bool _showAnyway = false;

  @override
  void dispose() {
    _expandCurve.dispose();
    _expand.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final expand = _expand.value < 0.5;
    if (reduce) {
      _expand.value = expand ? 1 : 0;
    } else {
      expand ? _expand.forward() : _expand.reverse();
    }
    setState(() {});
  }

  /// "Show anyway": the result sheet replaces the uncertain one, collapsed,
  /// rising again.
  void _revealGuess() {
    _expand.value = 0;
    setState(() => _showAnyway = true);
  }

  List<String> _notes(Diagnosis diagnosis, {required bool guess}) {
    final l10n = context.l10n;
    final chosen = widget.chosenCrop;
    return [
      if (guess) l10n.appNotSure,
      if (chosen != null && chosen != diagnosis.crop) l10n.cropMismatch(l10n.crop(diagnosis.crop), l10n.crop(chosen)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final outcome = widget.record.outcome;
    final guess = outcome is Refusal ? outcome.bestGuess : null;
    final shown = outcome is Diagnosis ? outcome : (_showAnyway ? guess : null);

    return LayoutBuilder(
      builder: (context, box) {
        final height = box.maxHeight;
        final top = topInset(context);
        final rest = height * ScanResultView.sheetFraction;
        final full = height - top - ScanResultView._expandedGap;

        final Widget sheet = shown != null
            ? DiagnosisSheet(
                diagnosis: shown,
                alternatives: widget.record.alternatives,
                notes: _notes(shown, guess: outcome is Refusal),
                expanded: _expand.value >= 0.5,
                othersOpen: _othersOpen,
                onToggleExpanded: _toggleExpanded,
                onToggleOthers: () => setState(() => _othersOpen = !_othersOpen),
                onDetails: widget.onDetails,
                onScanAnother: widget.onRetake,
              )
            : UncertainSheet(
                reason: (outcome as Refusal).reason,
                canShowAnyway: guess != null,
                onRetake: widget.onRetake,
                onShowAnyway: _revealGuess,
                onHome: widget.onHome,
              );

        return Stack(
          children: [
            Positioned.fill(
              child: ResultPhoto(
                image: widget.record.image,
                bytes: widget.photoBytes,
                sheetTop: height - rest,
                collapse: _expandCurve,
                dimmed: shown == null,
              ),
            ),
            Positioned(
              top: top,
              left: 16,
              child: RoundIconButton(glyph: LineGlyph.back, semanticLabel: context.l10n.back, onPressed: widget.onBack),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedBuilder(
                animation: _expandCurve,
                builder: (context, child) => SizedBox(height: rest + (full - rest) * _expandCurve.value, child: child),
                child: SheetEntrance(key: ValueKey(shown != null), kind: SheetEntranceKind.rise, child: sheet),
              ),
            ),
          ],
        );
      },
    );
  }
}
