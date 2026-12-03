import '../../domain/entities/certainty.dart';
import '../../domain/entities/crop.dart';
import '../../domain/entities/scan_record.dart';

/// JSON form of a [ScanRecord], version 1.
///
/// Enum values are stored by name so a reordered enum cannot silently turn a
/// saved "Late Blight" into another disease. An unknown name throws: a record
/// the app cannot read is dropped by the repository, never guessed at.
abstract final class ScanRecordCodec {
  static Map<String, Object?> encode(ScanRecord record) => {
    'id': record.id,
    'scannedAt': record.scannedAt.toIso8601String(),
    'outcome': _encodeOutcome(record.outcome),
    'image': switch (record.image) {
      PhotoScanImage(:final path) => {'type': 'photo', 'path': path},
      IllustrationScanImage(:final assetPath) => {'type': 'illustration', 'asset': assetPath},
    },
    'alternatives': record.alternatives,
  };

  static ScanRecord decode(Map<String, Object?> json) => ScanRecord(
    id: json['id']! as String,
    scannedAt: DateTime.parse(json['scannedAt']! as String),
    outcome: _decodeOutcome(json['outcome']! as Map<String, Object?>),
    image: _decodeImage(json['image']! as Map<String, Object?>),
    alternatives: [for (final a in (json['alternatives'] as List? ?? const [])) a as String],
  );

  static Map<String, Object?> _encodeOutcome(ScanOutcome outcome) => switch (outcome) {
    Diagnosis() => {'type': 'diagnosis', ..._encodeDiagnosis(outcome)},
    Refusal(:final reason, :final bestGuess) => {
      'type': 'refusal',
      'reason': reason.name,
      if (bestGuess != null) 'bestGuess': _encodeDiagnosis(bestGuess),
    },
  };

  static Map<String, Object?> _encodeDiagnosis(Diagnosis d) => {
    'classId': d.classId,
    'crop': d.crop.name,
    'certainty': d.certainty.name,
  };

  static ScanOutcome _decodeOutcome(Map<String, Object?> json) => switch (json['type']) {
    'diagnosis' => _decodeDiagnosis(json),
    'refusal' => Refusal(
      RefusalReason.values.byName(json['reason']! as String),
      bestGuess: json['bestGuess'] == null ? null : _decodeDiagnosis(json['bestGuess']! as Map<String, Object?>),
    ),
    final other => throw FormatException('Unknown scan outcome type', other),
  };

  static Diagnosis _decodeDiagnosis(Map<String, Object?> json) => Diagnosis(
    classId: json['classId']! as String,
    crop: Crop.values.byName(json['crop']! as String),
    certainty: Certainty.values.byName(json['certainty']! as String),
  );

  static ScanImage _decodeImage(Map<String, Object?> json) => switch (json['type']) {
    'photo' => PhotoScanImage(json['path']! as String),
    'illustration' => IllustrationScanImage(json['asset']! as String),
    final other => throw FormatException('Unknown scan image type', other),
  };
}
