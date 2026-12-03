import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/bottom_sheet_route.dart';
import '../../../widgets/line_icon.dart';

/// The confirm sheet: caution icon, "Delete your account?", what goes and
/// what stays, then "Delete account" and "Cancel". Resolves to true only when
/// the farmer confirms; Cancel, the scrim and system back all give false/null.
Future<bool?> showDeleteAccountSheet(BuildContext context) => Navigator.of(
  context,
).push(BottomSheetRoute<bool>(dismissLabel: context.l10n.cancel, builder: (context) => const _DeleteAccountBody()));

class _DeleteAccountBody extends StatelessWidget {
  const _DeleteAccountBody();

  /// `.csheet` gap.
  static const _gap = 14.0;
  static const _iconCircle = 64.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final children = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: _iconCircle,
          height: _iconCircle,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.cautionTint),
          alignment: Alignment.center,
          child: const LineIcon(LineGlyph.alert, size: 28, strokeWidth: 2.2),
        ),
      ),
      Semantics(header: true, child: Text(l10n.deleteAccountTitle, style: AppType.sheetTitle(lang))),
      Text(l10n.deleteAccountBody, style: AppType.body(lang)),
      AppButton(
        label: l10n.deleteAccount,
        style: AppButtonStyle.danger,
        onPressed: () => Navigator.of(context).pop(true),
      ),
      AppButton(label: l10n.cancel, style: AppButtonStyle.outline, onPressed: () => Navigator.of(context).pop(false)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: _gap), children[i]],
      ],
    );
  }
}
