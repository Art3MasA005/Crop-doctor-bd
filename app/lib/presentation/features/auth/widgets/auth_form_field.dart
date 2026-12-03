import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_typography.dart';

/// `.fld`: label above (15/600), 8 gap, the control, optional [extra] (the
/// password meter), and the error message, hidden until there is one.
class AuthFormField extends StatelessWidget {
  const AuthFormField({super.key, required this.label, required this.control, this.error, this.extra});

  final String label;
  final Widget control;
  final String? error;
  final Widget? extra;

  static const gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppType.fieldLabel(lang)),
        const SizedBox(height: gap),
        control,
        if (extra != null) ...[const SizedBox(height: gap), extra!],
        if (error != null) ...[const SizedBox(height: gap), FieldErrorText(key: ValueKey(error), message: error!)],
      ],
    );
  }
}

/// The error line fades in over 250 ms each time it appears.
class FieldErrorText extends StatelessWidget {
  const FieldErrorText({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 250),
    curve: AppCurves.ease,
    builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
    child: Semantics(liveRegion: true, child: Text(message, style: AppType.fieldError(context.appLanguage))),
  );
}
