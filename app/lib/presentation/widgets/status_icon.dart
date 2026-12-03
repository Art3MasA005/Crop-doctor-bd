import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/entities/scan_record.dart';

/// The four status marks from the design assets.
enum StatusKind {
  disease('assets/svg/status-disease.svg'),
  healthy('assets/svg/status-healthy.svg'),
  refusal('assets/svg/status-refusal.svg'),
  info('assets/svg/status-info.svg');

  const StatusKind(this.asset);
  final String asset;

  /// Red triangle for a disease, green check for healthy, the struck circle
  /// for "not sure" and "not a leaf", and the info mark for an unsupported
  /// crop. Semantic colours appear only on a diagnosis, always with words.
  static StatusKind of(ScanOutcome outcome) => switch (outcome) {
    Diagnosis(:final isHealthy) => isHealthy ? healthy : disease,
    Refusal(reason: RefusalReason.unsupportedCrop) => info,
    Refusal() => refusal,
  };
}

class StatusIcon extends StatelessWidget {
  const StatusIcon(this.kind, {super.key, this.size = 22});

  final StatusKind kind;
  final double size;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset(kind.asset, width: size, height: size, excludeFromSemantics: true);
}
