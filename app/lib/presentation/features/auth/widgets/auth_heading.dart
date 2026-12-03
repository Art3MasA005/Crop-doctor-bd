import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';

/// `.ahead`: auth title and one line of secondary body, 10 apart, with the
/// design's offset from the top bar (98 on Sign in, 62 on Sign up).
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.subtitle, required this.topMargin});

  final String title;
  final String subtitle;
  final double topMargin;

  static const signInTop = 98.0;
  static const signUpTop = 62.0;

  /// `.ahead { margin-bottom: 10px }`, on top of the column gap.
  static const bottomMargin = 10.0;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    return Padding(
      padding: EdgeInsets.only(top: topMargin, bottom: bottomMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: AppType.authTitle(lang))),
          const SizedBox(height: 10),
          Text(subtitle, style: AppType.bodySoft(lang)),
        ],
      ),
    );
  }
}
