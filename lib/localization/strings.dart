import 'strings_en.dart';

/// Localization registry. To add a language: create strings_xx.dart with a map containing EVERY key
/// of stringsEn, register it below, add spoken clips under assets/audio/voice/xx/, and the
/// completeness test (test/strings_test.dart) will tell you exactly which keys are missing.
/// Hindi (hi), Marathi (mr) and Spanish (es) are intentionally NOT registered yet:
/// NEEDS HUMAN ACTION: native-speaker reviewed translations + voice recordings.
class Strings {
  static const Map<String, Map<String, String>> _locales = {'en': stringsEn};

  static List<String> get supported => _locales.keys.toList();
  static String languageName(String locale) => _locales[locale]?['languageName'] ?? locale;

  static String t(String locale, String key, {Map<String, String> args = const {}}) {
    var s = _locales[locale]?[key] ?? stringsEn[key] ?? key;
    args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }

  /// Keys present in English but missing from [locale] (used by tests and tooling).
  static List<String> missingKeys(String locale) =>
      stringsEn.keys.where((k) => _locales[locale]?.containsKey(k) != true).toList();

  static Set<String> get allKeys => stringsEn.keys.toSet();
}
