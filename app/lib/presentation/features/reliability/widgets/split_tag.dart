import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';

/// `.tag`: the grey chip naming the split a number was measured on
/// (project rule: no accuracy figure without its split). Every number on the Reliability screen has one,
/// and so does every "Not measured yet".
class SplitTag extends StatelessWidget {
  const SplitTag(this.text, {super.key});

  final String text;

  static const _radius = 14.0;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    child: DecoratedBox(
      decoration: BoxDecoration(color: AppColors.pill, borderRadius: BorderRadius.circular(_radius)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Text(text, style: AppType.splitTag(context.appLanguage), softWrap: false),
      ),
    ),
  );
}
