# Adding a language (Hindi hi, Marathi mr, Spanish es)
1. Copy lib/localization/strings_en.dart to strings_xx.dart, rename the map (e.g. stringsHi), translate EVERY value, keep {placeholders}, set 'languageName' to the language's own name.
2. Register it in lib/localization/strings.dart: `'hi': stringsHi`.
3. Run `flutter test test/strings_test.dart`: it fails and lists missing keys until complete.
4. Record the voice lines (docs/VOICE_SCRIPT.md) into assets/audio/voice/xx/ and add that folder under `assets:` in pubspec.yaml.
5. Devanagari text needs no extra fonts on Android/iOS system fonts; verify rendering on device.
NEEDS HUMAN ACTION: native-speaker translation, review and voice recording. Machine translation is not recommended for a children's product.
Grammar caveat: prompts are templates with slots ("Can you find the {a}?"). Languages with gender/case agreement may need per-item full sentences; extend VoiceLines then.
