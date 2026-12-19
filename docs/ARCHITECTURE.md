# Architecture (v0.2)

**Stack:** Flutter (>= 3.27, Dart >= 3.4) + Flame for free-play worlds. Dependencies: flame, audioplayers, shared_preferences, url_launcher (only for the two parent-area links). No ads, analytics, crash, login or billing SDKs. No bitmap or audio assets are required to run.

## Decisions
- Portrait only (simpler toddler use, much less layout QA). iPad needs UIRequiresFullScreen (PLATFORM_CONFIG.md).
- No purchases in v1. No INTERNET permission in the release manifest, so offline is provable.
- **Art:** original procedural vector artwork (lib/art/art.dart) drawn with Canvas: 39 pieces incl. four characters, foods, shapes, house parts, world backgrounds. Same function draws in Flutter widgets and Flame components. Replace with commissioned art by changing paintArt only.
- **Audio:** `AudioService` -> `SoundBank` (bundled files under assets/audio/**, looked up once, misses cached) -> falls back to `Synth` (generated WAV: sfx, pentatonic notes, wordless character voices, 12 s music loop). Voice lines: recording if installed, else caption + soft prompt sound. `AudioBackend` is the only code touching the plugin (fake in tests). Never throws into gameplay.
- **Localization:** `Strings` registry + one map per language. Completeness test fails if a registered language lacks a key. Voice clips live in assets/audio/voice/<locale>/.
- **Game logic is pure Dart** (lib/logic): round generators, adaptive difficulty, memory board, house snapping, flower growth, note recorder. Widgets/Flame only render and forward input.
- **Adaptive difficulty:** two clean rounds up, two struggling rounds down, parent can pin level 1-3. Mistakes never penalise; two mistakes trigger a pulsing hint.
- **Session control:** `SessionController` (parent minutes, pauses in background), app shell replaces the route stack with a calm end screen; only the gated parent area can restart.
- **Parent gate:** 2 s hold on an unlabeled lock, then a typed question written in words, 3 tries then 30 s lockout.
- **Accessibility:** >= 96 dp targets (BigTap/ArtTile), Semantics labels, captions for every spoken line, reduced motion (static reactions, no ambient effects), high contrast (contrast filter + thick borders), baskets use symbols not just colour, no flashing (slowest pulses only).

## Layout
lib/art (procedural art, characters, backgrounds) - audio (service, backend, bank, synth, voice lines) - core - game (Flame worlds, session) - localization - logic (pure) - minigames (8) - parent - settings - ui - worlds (definitions). test/ mirrors it. tool/ has bootstrap, audit.py (static lint), check_assets.py (voice script + asset status).

## Worlds and games
Meadow (Find the Animal, Color Match) - Forest (Feed the Animal, Memory Friends) - Ocean (Shape Builder) - Space (Count the Stars) - Creative Land (Build a House, Music Garden). Each world is also an open free-play canvas with its own cause-and-effect.
