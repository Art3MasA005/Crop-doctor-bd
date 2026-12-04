import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/language.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_typography.dart';

extension LanguageLocale on Language {
  Locale get locale => Locale(name);

  AppLanguage get typography => this == Language.bn ? AppLanguage.bn : AppLanguage.en;
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// The active language, for picking the matching text style.
  AppLanguage get appLanguage => Localizations.localeOf(this).languageCode == 'bn' ? AppLanguage.bn : AppLanguage.en;

  String get localeName => Localizations.localeOf(this).languageCode;

  /// The active language as the domain knows it, for picking content.
  Language get language => Language.fromCode(localeName);
}

/// Dates on cards: "2 Dec" in English, "২ ডিসেম্বর" in Bangla (CLDR gives the
/// Bangla month name and Bangla digits).
String formatScanDate(BuildContext context, DateTime date) {
  final locale = context.localeName;
  return DateFormat(locale == 'bn' ? 'd MMMM' : 'd MMM', locale).format(date);
}

/// Bangla screens show counts in Bangla digits (handoff, "Decisions").
String localizedDigits(BuildContext context, String value) {
  if (context.localeName != 'bn') return value;
  const digits = '০১২৩৪৫৬৭৮৯';
  return value.replaceAllMapped(RegExp(r'\d'), (m) => digits[int.parse(m[0]!)]);
}
