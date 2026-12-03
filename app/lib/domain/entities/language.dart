/// The language the whole app is shown in.
///
/// One language at a time (design handoff, "Decisions that replace older
/// docs"). English is the default; the choice persists across launches.
enum Language {
  en,
  bn;

  static const fallback = Language.en;

  static Language fromCode(String? code) => Language.values.firstWhere((l) => l.name == code, orElse: () => fallback);

  Language get other => this == Language.en ? Language.bn : Language.en;
}
