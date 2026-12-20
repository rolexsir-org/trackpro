import 'package:flutter/widgets.dart';

enum LanguageAvailability { available, planned, researchOnly }

/// A language/script locale candidate, not a claim that a translation exists.
/// Region is optional until a region-specific edition has been reviewed.
class DeenLanguage {
  const DeenLanguage({
    required this.languageCode,
    this.scriptCode,
    this.regionCode,
    required this.name,
    required this.availability,
    required this.direction,
  });

  final String languageCode;
  final String? scriptCode;
  final String? regionCode;
  final String name;
  final LanguageAvailability availability;
  final TextDirection direction;

  String get code => [languageCode, scriptCode, regionCode]
      .whereType<String>()
      .join('-');

  Locale get locale => Locale.fromSubtags(
        languageCode: languageCode,
        scriptCode: scriptCode,
        countryCode: regionCode,
      );
}

/// Only English content is available. Script variants are planned separately
/// so Kashmiri, Punjabi and Uzbek are not silently collapsed into one script.
const deenLanguages = <DeenLanguage>[
  DeenLanguage(languageCode: 'en', scriptCode: 'Latn', name: 'English', availability: LanguageAvailability.available, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'ur', scriptCode: 'Arab', name: 'Urdu · Arabic script', availability: LanguageAvailability.planned, direction: TextDirection.rtl),
  DeenLanguage(languageCode: 'ar', scriptCode: 'Arab', name: 'Arabic · Arabic script', availability: LanguageAvailability.planned, direction: TextDirection.rtl),
  DeenLanguage(languageCode: 'bn', scriptCode: 'Beng', name: 'Bengali · Bengali script', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'hi', scriptCode: 'Deva', name: 'Hindi · Devanagari', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'id', scriptCode: 'Latn', name: 'Indonesian · Latin script', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'ms', scriptCode: 'Latn', name: 'Malay · Latin script', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'ks', scriptCode: 'Arab', name: 'Kashmiri · Arabic script', availability: LanguageAvailability.planned, direction: TextDirection.rtl),
  DeenLanguage(languageCode: 'ks', scriptCode: 'Deva', name: 'Kashmiri · Devanagari', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'ks', scriptCode: 'Latn', name: 'Kashmiri · Latin (informal online use)', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'ks', scriptCode: 'Shrd', name: 'Kashmiri · Sharada (historical/liturgical)', availability: LanguageAvailability.researchOnly, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'pa', scriptCode: 'Guru', name: 'Punjabi · Gurmukhi', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'pa', scriptCode: 'Arab', name: 'Punjabi · Shahmukhi', availability: LanguageAvailability.planned, direction: TextDirection.rtl),
  DeenLanguage(languageCode: 'ps', scriptCode: 'Arab', name: 'Pashto · Arabic script', availability: LanguageAvailability.planned, direction: TextDirection.rtl),
  DeenLanguage(languageCode: 'fa', scriptCode: 'Arab', name: 'Persian · Arabic script', availability: LanguageAvailability.planned, direction: TextDirection.rtl),
  DeenLanguage(languageCode: 'uz', scriptCode: 'Latn', name: 'Uzbek · Latin script', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'uz', scriptCode: 'Cyrl', name: 'Uzbek · Cyrillic', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'uz', scriptCode: 'Arab', name: 'Uzbek · Arabic script', availability: LanguageAvailability.planned, direction: TextDirection.rtl),
  DeenLanguage(languageCode: 'zh', scriptCode: 'Hans', name: 'Chinese · Simplified script', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'zh', scriptCode: 'Hant', name: 'Chinese · Traditional script', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'ja', scriptCode: 'Jpan', name: 'Japanese', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
  DeenLanguage(languageCode: 'ko', scriptCode: 'Kore', name: 'Korean', availability: LanguageAvailability.planned, direction: TextDirection.ltr),
];

String _canonicalTag(String value) {
  final parts = value.replaceAll('_', '-').split('-');
  if (parts.isEmpty) return '';
  return parts.asMap().entries.map((entry) {
    final index = entry.key;
    final part = entry.value;
    if (index == 0) return part.toLowerCase();
    if (part.length == 4) return '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}';
    if (part.length == 2 || (part.length == 3 && int.tryParse(part) != null)) return part.toUpperCase();
    return part.toLowerCase();
  }).join('-');
}

/// Resolve an implemented edition only. Planned or ambiguous script/region
/// requests fall back to English until that exact reviewed locale is available.
DeenLanguage resolveAvailableLanguage(String localeTag) {
  final tag = _canonicalTag(localeTag);
  for (final language in deenLanguages) {
    if (language.code == tag && language.availability == LanguageAvailability.available) return language;
  }
  final languageCode = tag.split('-').first;
  final matches = deenLanguages.where((language) =>
      language.languageCode == languageCode && language.availability == LanguageAvailability.available).toList();
  if (matches.length == 1) return matches.single;
  return deenLanguages.firstWhere((language) => language.languageCode == 'en');
}

/// Layout direction can be known for a planned script even though its text is
/// unavailable. Unknown/underspecified tags use the safe English LTR fallback.
TextDirection directionForLanguage(String localeTag) {
  final tag = _canonicalTag(localeTag);
  for (final language in deenLanguages) {
    if (language.code == tag) return language.direction;
  }
  final parts = tag.split('-');
  if (parts.length >= 2) {
    final languageCode = parts.first;
    final second = parts[1];
    final scriptCode = second.length == 4 ? second : null;
    if (scriptCode != null) {
      final matches = deenLanguages.where((language) =>
          language.languageCode == languageCode && language.scriptCode == scriptCode).toList();
      if (matches.length == 1) return matches.single.direction;
    }
  }
  final languageVariants = deenLanguages.where((language) => language.languageCode == parts.first).toList();
  final directions = languageVariants.map((language) => language.direction).toSet();
  if (directions.length == 1) return directions.single;
  return TextDirection.ltr;
}
