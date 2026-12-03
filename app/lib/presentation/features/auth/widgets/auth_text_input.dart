import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import 'auth_input_box.dart';

/// A text field inside an [AuthInputBox], with optional [leading] (the +880
/// prefix) and [trailing] (the eye button).
class AuthTextInput extends StatefulWidget {
  const AuthTextInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.hasError,
    required this.onChanged,
    this.leading,
    this.trailing,
    this.obscure = false,
    this.keyboardType,
    this.inputFormatters,
    this.autofillHints,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.capitalization = TextCapitalization.none,
    this.style = InputBoxStyle.auth,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final bool hasError;
  final ValueChanged<String> onChanged;
  final Widget? leading;
  final Widget? trailing;
  final bool obscure;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final TextCapitalization capitalization;
  final InputBoxStyle style;

  /// Shown but not editable (Profile for someone without an account).
  final bool readOnly;

  @override
  State<AuthTextInput> createState() => _AuthTextInputState();
}

class _AuthTextInputState extends State<AuthTextInput> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(AuthTextInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChange);
      widget.focusNode.addListener(_onFocusChange);
    }
  }

  /// Trivial local UI state: only the ring depends on it.
  void _onFocusChange() => setState(() {});

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthInputBox(
    focused: widget.focusNode.hasFocus,
    hasError: widget.hasError,
    style: widget.style,
    child: Row(
      children: [
        if (widget.leading != null) ...[widget.leading!, const SizedBox(width: 10)],
        Expanded(
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            readOnly: widget.readOnly,
            obscureText: widget.obscure,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            autofillHints: widget.autofillHints,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.capitalization,
            style: AppType.input,
            cursorColor: AppColors.ink,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 17),
              hintText: widget.hint,
              hintStyle: AppType.inputPlaceholder,
            ),
          ),
        ),
        ?widget.trailing,
      ],
    ),
  );
}
