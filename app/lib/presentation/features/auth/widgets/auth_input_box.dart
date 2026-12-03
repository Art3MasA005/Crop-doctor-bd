import 'package:flutter/widgets.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';

/// Which input look: the flat auth screens, or the rest of the app.
enum InputBoxStyle {
  /// `.auth .inp`: white, border 1.5 #D9DED3, radius 16.
  auth,

  /// `.inp` (Profile): white .78, border 1.5 ink .16, radius 20.
  app,
}

/// The 58 high input box of the account forms.
///
/// Focus: ink border plus a 4 px lime ring. Error: red border plus a 4 px
/// red ring, which wins over focus as in the prototype's cascade. Changes
/// animate 250 ms with CSS `ease`.
class AuthInputBox extends StatelessWidget {
  const AuthInputBox({
    super.key,
    required this.focused,
    required this.hasError,
    required this.child,
    this.trailingPadding = 6,
    this.style = InputBoxStyle.auth,
  });

  final bool focused;
  final bool hasError;
  final Widget child;
  final double trailingPadding;
  final InputBoxStyle style;

  static const _transition = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final auth = style == InputBoxStyle.auth;
    final focusRing = auth ? AppColors.authFocusRing : AppColors.inputFocusRing;
    final borderColor = hasError
        ? AppColors.disease
        : focused
        ? AppColors.ink
        : auth
        ? AppColors.authBorder
        : AppColors.inkHairline;
    final ring = hasError
        ? (auth ? AppColors.authErrorRing : AppColors.inputErrorRing)
        : focused
        ? focusRing
        : focusRing.withValues(alpha: 0);
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : _transition,
      curve: Curves.ease,
      constraints: const BoxConstraints(minHeight: AppSize.inputHeight),
      padding: EdgeInsets.only(left: 16, right: trailingPadding),
      decoration: BoxDecoration(
        color: auth ? AppColors.white : AppColors.inputFill,
        borderRadius: BorderRadius.circular(auth ? AppRadius.authInput : AppRadius.input),
        border: Border.all(color: borderColor, width: AppSize.inputBorder),
        boxShadow: [BoxShadow(color: ring, spreadRadius: AppSize.focusRing)],
      ),
      child: child,
    );
  }
}
