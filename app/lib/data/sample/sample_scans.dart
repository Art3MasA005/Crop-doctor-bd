import '../../domain/entities/certainty.dart';
import '../../domain/entities/crop.dart';
import '../../domain/entities/scan_record.dart';

/// The prototype's five history entries (2 Dec to 28 Nov), for checking the
/// populated Home against the design screenshots and for widget tests.
///
/// Only used when the app is started with
/// `--dart-define=CROP_DOCTOR_SAMPLE_SCANS=true`. Release builds never show
/// these: they are illustrations, not results the model produced.
List<ScanRecord> sampleScans({int year = 2026}) => [
  ScanRecord(
    id: 'sample-late-blight',
    scannedAt: DateTime(year, 12, 2),
    outcome: const Diagnosis(classId: 'potato___late_blight', crop: Crop.potato, certainty: Certainty.fairlySure),
    image: const IllustrationScanImage('assets/svg/cutout-potato-late-blight.svg'),
  ),
  ScanRecord(
    id: 'sample-brown-spot',
    scannedAt: DateTime(year, 12, 1),
    outcome: const Diagnosis(classId: 'rice___brown_spot', crop: Crop.rice, certainty: Certainty.likely),
    image: const IllustrationScanImage('assets/svg/cutout-rice-brown-spot.svg'),
  ),
  ScanRecord(
    id: 'sample-healthy-tomato',
    scannedAt: DateTime(year, 11, 30),
    outcome: const Diagnosis(classId: 'tomato___healthy', crop: Crop.tomato, certainty: Certainty.fairlySure),
    image: const IllustrationScanImage('assets/svg/cutout-tomato-healthy.svg'),
  ),
  ScanRecord(
    id: 'sample-not-a-leaf',
    scannedAt: DateTime(year, 11, 29),
    outcome: const Refusal(RefusalReason.notALeaf),
    image: const IllustrationScanImage('assets/svg/cutout-stone-not-a-leaf.svg'),
  ),
  ScanRecord(
    id: 'sample-unsupported',
    scannedAt: DateTime(year, 11, 28),
    outcome: const Refusal(RefusalReason.unsupportedCrop),
    image: const IllustrationScanImage('assets/svg/cutout-betel-unsupported.svg'),
  ),
];
