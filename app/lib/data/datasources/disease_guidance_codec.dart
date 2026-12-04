import '../../domain/entities/disease_guidance.dart';

/// Reads `assets/content/diseases_bn.json`.
///
/// A citation naming a source the file does not list is a broken entry, so
/// it throws rather than showing advice with no traceable origin.
abstract final class DiseaseGuidanceCodec {
  static const supportedSchema = 1;

  static Map<String, DiseaseGuidance> decode(Map<String, dynamic> json) {
    if (json['schema_version'] != supportedSchema) {
      throw FormatException('Unsupported diseases_bn schema: ${json['schema_version']}');
    }
    final sources = json['sources'] as Map<String, dynamic>;
    final classes = json['classes'] as Map<String, dynamic>;
    return {for (final MapEntry(:key, :value) in classes.entries) key: _entry(value as Map<String, dynamic>, sources)};
  }

  static DiseaseGuidance _entry(Map<String, dynamic> json, Map<String, dynamic> sources) {
    if (json['healthy'] == true) return DiseaseGuidance.none;
    Guidance? one(Object? item) => item == null ? null : _guidance(item as Map<String, dynamic>, sources);
    List<Guidance> many(Object? items) => [
      for (final item in items as List? ?? const []) _guidance(item as Map<String, dynamic>, sources),
    ];
    final treatment = json['treatment'] as Map<String, dynamic>? ?? const {};
    return DiseaseGuidance(
      symptoms: one(json['symptoms']),
      cause: one(json['cause']),
      cultural: many(treatment['cultural']),
      chemical: many(treatment['chemical']),
      prevention: many(json['prevention']),
      warnings: many(json['warnings']),
      whenToConsult: one(json['when_to_consult']),
    );
  }

  static Guidance _guidance(Map<String, dynamic> json, Map<String, dynamic> sources) {
    final cite = json['cite'] as Map<String, dynamic>;
    final source = sources[cite['src']] as Map<String, dynamic>?;
    if (source == null) throw FormatException('Citation to an unlisted source', cite['src']);
    return Guidance(
      json['text'] as String,
      Citation(
        publisher: source['publisher'] as String,
        title: source['title'] as String,
        edition: source['edition'] as String?,
        at: cite['at'] as String,
        english: _englishCitation(source, cite),
      ),
      translation: json['text_en'] as String?,
    );
  }

  static Citation? _englishCitation(Map<String, dynamic> source, Map<String, dynamic> cite) {
    final (publisher, title, at) = (source['publisher_en'], source['title_en'], cite['at_en']);
    if (publisher is! String || title is! String || at is! String) return null;
    return Citation(publisher: publisher, title: title, edition: source['edition_en'] as String?, at: at);
  }
}
