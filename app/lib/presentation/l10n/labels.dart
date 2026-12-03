import '../../domain/entities/certainty.dart';
import '../../domain/entities/crop.dart';
import '../../domain/entities/division.dart';
import '../../domain/entities/scan_record.dart';
import '../../l10n/app_localizations.dart';

/// Maps domain values to their ARB strings. The domain layer carries no
/// display text, so this is the only place a value becomes words.
extension DomainLabels on AppLocalizations {
  String crop(Crop crop) => switch (crop) {
    Crop.rice => cropRice,
    Crop.potato => cropPotato,
    Crop.tomato => cropTomato,
    Crop.corn => cropCorn,
  };

  String certainty(Certainty certainty) => switch (certainty) {
    Certainty.fairlySure => certaintyFairlySure,
    Certainty.likely => certaintyLikely,
    Certainty.notSure => certaintyNotSure,
  };

  String division(Division division) => switch (division) {
    Division.barishal => divisionBarishal,
    Division.chattogram => divisionChattogram,
    Division.dhaka => divisionDhaka,
    Division.khulna => divisionKhulna,
    Division.mymensingh => divisionMymensingh,
    Division.rajshahi => divisionRajshahi,
    Division.rangpur => divisionRangpur,
    Division.sylhet => divisionSylhet,
  };

  String refusalTitle(RefusalReason reason) => switch (reason) {
    RefusalReason.notSure => refusalNotSure,
    RefusalReason.notALeaf => refusalNotALeaf,
    RefusalReason.unsupportedCrop => refusalUnsupported,
  };

  /// Title of a saved scan. A refused scan shows its refusal title, never a
  /// disease name (acceptance checklist).
  String scanTitle(ScanOutcome outcome) => switch (outcome) {
    Diagnosis(:final classId) => diseaseName(classId),
    Refusal(:final reason) => refusalTitle(reason),
  };

  /// Display name of a model class. An unknown id is a bundling error (model
  /// and app out of sync), so it fails loudly instead of showing a guess.
  String diseaseName(String classId) => switch (classId) {
    'corn___common_rust' => diseaseCornCommonRust,
    'corn___gray_leaf_spot' => diseaseCornGrayLeafSpot,
    'corn___healthy' => diseaseCornHealthy,
    'corn___northern_leaf_blight' => diseaseCornNorthernLeafBlight,
    'potato___early_blight' => diseasePotatoEarlyBlight,
    'potato___healthy' => diseasePotatoHealthy,
    'potato___late_blight' => diseasePotatoLateBlight,
    'rice___bacterial_leaf_blight' => diseaseRiceBacterialLeafBlight,
    'rice___brown_spot' => diseaseRiceBrownSpot,
    'rice___healthy' => diseaseRiceHealthy,
    'rice___tungro' => diseaseRiceTungro,
    'tomato___bacterial_spot' => diseaseTomatoBacterialSpot,
    'tomato___early_blight' => diseaseTomatoEarlyBlight,
    'tomato___healthy' => diseaseTomatoHealthy,
    'tomato___late_blight' => diseaseTomatoLateBlight,
    'tomato___leaf_mold' => diseaseTomatoLeafMold,
    'tomato___septoria_leaf_spot' => diseaseTomatoSeptoriaLeafSpot,
    'tomato___yellow_leaf_curl_virus' => diseaseTomatoYellowLeafCurlVirus,
    _ => throw ArgumentError.value(classId, 'classId', 'No display name for model class'),
  };
}
