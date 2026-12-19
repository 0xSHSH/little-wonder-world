# Testing

## Automated (written, NOT yet executed - no Flutter SDK in the authoring environment)
Run: `flutter test` (and `flutter analyze`). Static lint without Dart: `python3 tool/audit.py`.
| File | Covers |
|---|---|
| logic_test.dart | adaptive level, rounds runner, every round generator x 3 levels x 200 seeds, memory board, house snapping, recorder, flower growth, content consistency |
| parental_gate_test.dart | number words, question properties, pass/fail, lockout + unlock |
| synth_test.dart | WAV header/length, pitch maths, every sfx/note/character voice/music loop |
| audio_service_test.dart | asset priority, synth fallback, volume maths, one lookup per file, throwing backend, captions, music lifecycle |
| strings_test.dart | locale completeness, fallback, placeholders, every voice line + content/world/game name resolves |
| settings_session_test.dart | persistence, corruption, clamping, progress, reset vs erase-all, timer end/restart/background |
| art_test.dart | all 39 artworks x moods x tints x odd sizes, all backgrounds, ArtWidget, character reactions |
| screens_test.dart | gate screen (pass, lockout, close), parent area (switches, progress, erase-all with confirm/cancel), home + intro, session-end screen |
| minigames_test.dart | all 8 games build in normal + reduced motion; Find (full run + wrong taps), Count (full run), Music (progress), Memory, House drag |

## NOT covered by automated tests (NEEDS HUMAN ACTION)
- The Flame worlds (WorldGame): no tests exist. Manually verify every world: drag cloud over seeds, feed forest animals, tap fish/stars/planets, place and drag stickers, clear.
- Real audio output, interruptions (calls, headphones unplug), background/foreground, low memory.
- Real-device performance on a low-end Android phone, an iPhone and an iPad; multiple screen sizes.
- TalkBack and VoiceOver walkthrough; high-contrast and reduced-motion on device.
- Toddler usability test with real children and a parent present.

## Manual smoke checklist
1 Fresh install: intro shows, any touch dismisses, never shown again. 2 Each world opens, reacts to every tap/drag. 3 Each game: finish, "play again", home. 4 Wrong answers: gentle, hint after 2. 5 Parent: hold lock 2 s, wrong answers x3 lock, correct opens; each setting takes effect; erase-all works. 6 Session limit 5 min: calm end screen appears even inside a game; only parent can restart. 7 Airplane mode: everything works. 8 Kill/restart: settings and progress persist.
