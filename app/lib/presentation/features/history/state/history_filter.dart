import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/crop.dart';

class HistoryFilterState {
  const HistoryFilterState({this.crop, this.changed = false});

  /// Null shows every scan ("All").
  final Crop? crop;

  /// Whether the farmer has picked a filter since History opened. The list
  /// then restaggers from its first row, as the prototype's does, instead of
  /// continuing the screen's entrance numbering.
  final bool changed;

  /// Refusals have no crop, so they only appear under All.
  bool shows(Crop? recordCrop) => crop == null || recordCrop == crop;
}

/// The crop filter, reset each time History opens.
class HistoryFilter extends AutoDisposeNotifier<HistoryFilterState> {
  @override
  HistoryFilterState build() => const HistoryFilterState();

  void select(Crop? crop) => state = HistoryFilterState(crop: crop, changed: true);
}

final historyFilterProvider = AutoDisposeNotifierProvider<HistoryFilter, HistoryFilterState>(HistoryFilter.new);
