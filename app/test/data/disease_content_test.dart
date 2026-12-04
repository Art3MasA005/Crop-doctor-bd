import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the sourcing rules of assets/content/diseases_bn.json: farmers act
/// on this text, so a value without a citation, or a gap without a TODO, is
/// a defect even when the app still renders.
void main() {
  const todoMarker = 'TODO: verify against BRRI publication';
  final content = jsonDecode(File('assets/content/diseases_bn.json').readAsStringSync()) as Map<String, Object?>;
  final sources = content['sources']! as Map<String, Object?>;
  final classes = content['classes']! as Map<String, Object?>;

  Iterable<Map<String, Object?>> citedItems(Map<String, Object?> entry) sync* {
    for (final key in ['symptoms', 'cause', 'when_to_consult']) {
      if (entry[key] case final Map<String, Object?> item) yield item;
    }
    final treatment = entry['treatment']! as Map<String, Object?>;
    for (final key in ['cultural', 'chemical', 'prevention', 'warnings']) {
      final list = (key == 'prevention' || key == 'warnings') ? entry[key] : treatment[key];
      yield* (list! as List).cast<Map<String, Object?>>();
    }
  }

  test('covers exactly the 18 crop classes the model emits, and no rejection class', () {
    final labels = jsonDecode(File('assets/models/labels.json').readAsStringSync()) as Map<String, Object?>;
    final cropClasses = {
      for (final c in (labels['classes']! as List).cast<Map<String, Object?>>())
        if (c['crop'] != '_none') c['name']! as String,
    };
    expect(cropClasses, hasLength(18));
    expect(classes.keys.toSet(), cropClasses);
  });

  test('healthy classes carry no advice at all', () {
    for (final MapEntry(:key, :value) in classes.entries.where((e) => e.key.endsWith('___healthy'))) {
      expect(value, {'healthy': true}, reason: key);
    }
  });

  final diseases = {
    for (final e in classes.entries)
      if (!e.key.endsWith('___healthy')) e.key: e.value! as Map<String, Object?>,
  };

  test('every shown sentence cites a listed source and a page or entry', () {
    for (final MapEntry(key: name, value: entry) in diseases.entries) {
      for (final item in citedItems(entry)) {
        expect((item['text'] as String?)?.trim(), isNotEmpty, reason: name);
        final cite = item['cite']! as Map<String, Object?>;
        expect(sources.keys, contains(cite['src']), reason: '$name: ${item['text']}');
        expect((cite['at'] as String?)?.trim(), isNotEmpty, reason: '$name: ${item['text']}');
      }
    }
  });

  test('every missing field is listed as a TODO, never silently empty', () {
    for (final MapEntry(key: name, value: entry) in diseases.entries) {
      final todo = (entry['todo']! as List).cast<String>();
      expect(todo, everyElement(contains(todoMarker)), reason: name);
      bool listed(String field) => todo.any((t) => t.startsWith('$field:') || t.startsWith('all fields:'));
      for (final field in ['symptoms', 'cause', 'when_to_consult']) {
        if (entry[field] == null) expect(listed(field), isTrue, reason: '$name.$field is null without a TODO');
      }
      final treatment = entry['treatment']! as Map<String, Object?>;
      for (final kind in ['cultural', 'chemical']) {
        if ((treatment[kind]! as List).isEmpty) {
          expect(listed('treatment.$kind'), isTrue, reason: '$name.treatment.$kind is empty without a TODO');
        }
      }
    }
  });

  test('every disease, even one with nothing else sourced, says when to get expert advice', () {
    // A page of placeholders with no pointer to an expert leaves the farmer
    // with nowhere to go; this section is the one that must never be empty.
    for (final MapEntry(key: name, value: entry) in diseases.entries) {
      expect(entry['when_to_consult'], isA<Map<String, Object?>>(), reason: name);
    }
  });

  group('English translations', () {
    // The English app shows text_en. A translation that drops or changes a
    // number gives a farmer the wrong dose, so every number in the Bangla
    // quote must appear in the translation, and no number may be added.
    List<String> numbers(String s) {
      const bangla = '০১২৩৪৫৬৭৮৯';
      final latin = s.replaceAllMapped(RegExp('[$bangla]'), (m) => '${bangla.indexOf(m[0]!)}');
      return RegExp(r'\d+(?:\.\d+)?').allMatches(latin).map((m) => m[0]!).toList()..sort();
    }

    final items = [for (final entry in diseases.values) ...citedItems(entry)];

    test('every quoted sentence has one, with an English page reference', () {
      for (final item in items) {
        expect((item['text_en'] as String?)?.trim(), isNotEmpty, reason: '${item['text']}');
        expect(((item['cite']! as Map<String, Object?>)['at_en'] as String?)?.trim(), isNotEmpty);
      }
    });

    test('keeps every number of the quote, and adds none', () {
      for (final item in items) {
        final bn = item['text']! as String;
        expect(numbers(item['text_en']! as String), numbers(bn), reason: bn);
      }
    });

    test('keeps every name the quote prints in Latin script', () {
      // DPN, TYLCV, Phytophthora infestans: already English in the source.
      for (final item in items) {
        final bn = item['text']! as String;
        for (final word in RegExp(r'[A-Za-z]{2,}').allMatches(bn).map((m) => m[0]!)) {
          expect(item['text_en'], contains(word), reason: bn);
        }
      }
    });

    test('every source names its publisher and title in English', () {
      for (final MapEntry(:key, value: source) in sources.entries) {
        final s = source! as Map<String, Object?>;
        expect(s['publisher_en'], isA<String>(), reason: key);
        expect(s['title_en'], isA<String>(), reason: key);
      }
    });
  });

  test('no chemical advice recommends a metalaxyl-group fungicide', () {
    // BARI's Krishi Projukti Hatboi (10th ed., p. 30): Phytophthora infestans
    // now resists metalaxyl, so that group must no longer be used. The DAE
    // pages still list it, which is why this is checked rather than trusted.
    for (final MapEntry(key: name, value: entry) in diseases.entries) {
      final chemical = ((entry['treatment']! as Map<String, Object?>)['chemical']! as List).cast<Map<String, Object?>>();
      final prevention = (entry['prevention']! as List).cast<Map<String, Object?>>();
      for (final item in [...chemical, ...prevention]) {
        expect(item['text'], isNot(contains('মেটালেক্সিল')), reason: name);
        expect(item['text'], isNot(contains('রিডোমিল')), reason: name);
      }
    }
  });
}
