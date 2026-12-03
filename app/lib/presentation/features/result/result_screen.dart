import 'package:flutter/widgets.dart';

import '../../../domain/entities/scan_record.dart';
import '../../navigation/app_navigator.dart';
import '../../theme/app_colors.dart';
import 'scan_result_view.dart';

/// A saved scan opened from Home or History. Back returns there.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.record});

  final ScanRecord record;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.background,
    child: ScanResultView(
      record: record,
      onBack: () => Navigator.of(context).pop(),
      onRetake: () => AppNavigator.retakeFromResult(context),
      onHome: () => Navigator.of(context).pop(),
      onDetails: () => AppNavigator.openDetail(context, record),
    ),
  );
}
