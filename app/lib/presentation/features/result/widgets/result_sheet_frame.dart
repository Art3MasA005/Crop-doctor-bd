import 'package:flutter/widgets.dart';

import '../../../motion/entrance_stagger.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/glass_sheet.dart';

/// `.sheet.res`: the result and uncertain sheets. An optional handle, a body
/// that scrolls (padding 2 20 18, gap 14), and a footer under a hairline
/// (padding 12 20 18, gap 10). Body items stagger in; the footer does not
/// (the prototype staggers `.sbody` and `.pills`, never `.sfoot`).
class ResultSheetFrame extends StatelessWidget {
  const ResultSheetFrame({super.key, required this.body, required this.footer, this.handle});

  /// Already wrapped in [StaggerItem]s by the caller, which knows the
  /// prototype's numbering (lists continue from their container's index).
  final List<Widget> body;
  final List<Widget> footer;
  final Widget? handle;

  static const _bodyGap = 14.0;
  static const _footerGap = 10.0;

  @override
  Widget build(BuildContext context) => GlassSheet(
    top: AppColors.resultSheetTop,
    bottom: AppColors.resultSheetBottom,
    child: EntranceStagger(
      child: Column(
        children: [
          ?handle,
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < body.length; i++) ...[if (i > 0) const SizedBox(height: _bodyGap), body[i]],
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 18 + MediaQuery.paddingOf(context).bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < footer.length; i++) ...[if (i > 0) const SizedBox(height: _footerGap), footer[i]],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
