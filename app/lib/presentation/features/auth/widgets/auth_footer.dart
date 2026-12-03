import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/underlined_link.dart';

/// `.foot`: "New to Crop Doctor? Create an account", centred.
class AuthFooter extends StatelessWidget {
  const AuthFooter({super.key, required this.prompt, required this.action, required this.onAction});

  final String prompt;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(prompt, style: AppType.footnote(context.appLanguage)),
        UnderlinedLink(label: action, onTap: onAction),
      ],
    ),
  );
}
