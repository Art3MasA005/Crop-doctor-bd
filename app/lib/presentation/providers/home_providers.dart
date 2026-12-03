import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/crop.dart';
import '../../domain/entities/scan_record.dart';
import 'dependencies.dart';

/// Saved scans, newest first.
final scanHistoryProvider = FutureProvider<List<ScanRecord>>((ref) => ref.watch(loadScanHistoryProvider)());

/// The crop chosen on Home or in the camera sheet. Null means Auto-detect.
class SelectedCrop extends Notifier<Crop?> {
  @override
  Crop? build() => null;

  void select(Crop? crop) => state = crop;
}

final selectedCropProvider = NotifierProvider<SelectedCrop, Crop?>(SelectedCrop.new);
