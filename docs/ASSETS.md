# Assets

The Android and iOS launchers use a custom bear icon. Game scenes and characters are drawn in Dart. Music is an original synthesized loop in assets/audio/music/theme.mp3. The game generates effects, notes and wordless character sounds locally.

The 68 English prompts in assets/audio/voice/en are synthesized with Piper using the [LJSpeech medium voice](https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ljspeech/medium). The game bundles only the resulting audio. Review pronunciation and timing on a phone, check licensing for distribution, and capture store screenshots before release.

Use test/assets_test.dart to confirm all referenced prompts and the theme are bundled. Optional MP3 files in the sfx, notes and char folders override synthesized sounds.
