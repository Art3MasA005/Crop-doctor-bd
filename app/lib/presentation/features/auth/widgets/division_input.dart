import 'package:flutter/widgets.dart';

import '../../../../domain/entities/division.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';
import 'auth_input_box.dart';
import 'division_picker.dart';

/// The Division "select": placeholder grey until chosen, chevron 22 on the
/// right. Shows the focus ring while the picker is open.
class DivisionInput extends StatefulWidget {
  const DivisionInput({
    super.key,
    required this.value,
    required this.onChanged,
    required this.hasError,
    required this.focusNode,
    this.style = InputBoxStyle.auth,
  });

  final Division? value;

  /// Null shows the value without opening the picker.
  final ValueChanged<Division>? onChanged;
  final InputBoxStyle style;
  final bool hasError;
  final FocusNode focusNode;

  @override
  State<DivisionInput> createState() => _DivisionInputState();
}

class _DivisionInputState extends State<DivisionInput> {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  Future<void> _pick() async {
    widget.focusNode.requestFocus();
    setState(() => _open = true);
    final chosen = await showDivisionPicker(context, selected: widget.value);
    if (!mounted) return;
    setState(() => _open = false);
    if (chosen != null) widget.onChanged?.call(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = widget.value;
    return Focus(
      focusNode: widget.focusNode,
      child: Pressable(
        onTap: widget.onChanged == null ? null : _pick,
        semanticLabel: '${l10n.fieldDivision}. ${value == null ? l10n.divisionPlaceholder : l10n.division(value)}',
        child: AuthInputBox(
          focused: _open || widget.focusNode.hasFocus,
          hasError: widget.hasError,
          style: widget.style,
          child: SizedBox(
            height: 54,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value == null ? l10n.divisionPlaceholder : l10n.division(value),
                    style: value == null ? AppType.inputPlaceholder : AppType.input,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: LineIcon(LineGlyph.chevronDown, size: 22, strokeWidth: 2.2, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
