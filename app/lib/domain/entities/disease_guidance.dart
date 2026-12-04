import 'language.dart';

/// Where one piece of guidance comes from, shown under it so a farmer or an
/// extension officer can look it up.
class Citation {
  const Citation({required this.publisher, required this.title, this.edition, required this.at, this.english});

  final String publisher;
  final String title;
  final String? edition;

  /// Page or entry within the publication, as printed ("পৃ. ৮৫").
  final String at;

  /// The same reference written out in English ("BRRI, Adhunik Dhaner Chash
  /// 2025, p. 85"). It still points at the Bangla publication.
  final Citation? english;

  Citation inLanguage(Language language) => language == Language.en ? english ?? this : this;
}

/// One sentence of guidance, quoted from [citation]. There is no way to make
/// one without a citation: unsourced advice has no place in this app.
///
/// [text] is the Bangla quote and stays the authority. [translation] is its
/// English rendering for the English app: same numbers, doses and product
/// names, nothing added.
class Guidance {
  const Guidance(this.text, this.citation, {this.translation});

  final String text;
  final Citation citation;
  final String? translation;

  bool isTranslatedIn(Language language) => language == Language.en && translation != null;

  String textIn(Language language) => isTranslatedIn(language) ? translation! : text;
}

/// What the detail screen says about one class.
///
/// A null or empty field means no government source has been found for it
/// yet, and the screen shows "Not verified yet" there instead.
class DiseaseGuidance {
  const DiseaseGuidance({
    this.symptoms,
    this.cause,
    this.cultural = const [],
    this.chemical = const [],
    this.prevention = const [],
    this.warnings = const [],
    this.whenToConsult,
  });

  /// Nothing sourced: every section shows its placeholder.
  static const none = DiseaseGuidance();

  final Guidance? symptoms;
  final Guidance? cause;

  /// Measures without pesticides: fertiliser, water, field hygiene.
  final List<Guidance> cultural;

  /// Pesticide, fungicide or bactericide use, each with its dose as published.
  final List<Guidance> chemical;
  final List<Guidance> prevention;

  /// Cautions the source attaches to chemical use (banned groups, protective
  /// gear). Shown with the chemical advice, never without it.
  final List<Guidance> warnings;
  final Guidance? whenToConsult;
}
