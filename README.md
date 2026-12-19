# Little Wonder World

Offline Flutter and Flame game for young children. Explore five worlds or play eight short activities with English narration, illustrated characters and music. Hold the parent control and complete the adult check to change sound, accessibility, difficulty and session settings.

## Development

Use Flutter 3.32.8 with the checked-in lockfile. Android and iOS projects are included. Use a configured Android SDK or a Mac with Xcode and CocoaPods.

    flutter pub get
    flutter analyze
    flutter test
    flutter run

GitHub Actions checks Android and unsigned iOS builds. Download the Android test APK from the successful Mobile checks run. Debug builds are for testing only.

## Assets

The game draws scenes and characters in Dart and synthesizes effects and notes offline. The 68 English MP3 prompts were synthesized with [Piper en_US LJSpeech medium](https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ljspeech/medium). No speech model or online service is required on the device. Music is an original 36-second synthesized bell loop.

## Before distribution

Verify identifiers and configure your own signing credentials outside source control. Review privacy and support copy and publish public pages. Pass their HTTPS addresses with --dart-define=PRIVACY_URL=... and --dart-define=SUPPORT_URL=... during release builds. Offline help and privacy information are available without these values.

Test sound, touch targets, session limits, parent controls, accessibility and layout on physical phones and tablets. Complete store disclosures and obtain approval before distribution. See docs/CHECKLISTS.md for outstanding review. Older design and planning notes describe the original prototype.
