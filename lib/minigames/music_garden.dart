import 'package:flutter/material.dart';
import '../art/art.dart';
import '../art/characters.dart';
import '../audio/voice_lines.dart';
import '../logic/content.dart';
import '../logic/rounds.dart';
import '../ui/common.dart';
import '../worlds/world_def.dart';

/// Purely creative: five flowers play a pentatonic scale (no wrong notes). The last notes can be replayed.
class MusicGardenGame extends StatefulWidget {
  const MusicGardenGame({super.key});
  @override
  State<MusicGardenGame> createState() => _MusicGardenGameState();
}

class _MusicGardenGameState extends State<MusicGardenGame> with GameBase {
  final NoteRecorder rec = NoteRecorder();
  final GlobalKey<CharacterWidgetState> pip = GlobalKey();
  int? active;
  bool recorded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    initOnce(1);
  }

  @override
  void onInit() => later(350, () => sv.audio.say(VoiceLines.music));

  void _play(int i, {bool record = true}) {
    sv.audio.note(pentatonic[i]);
    pip.currentState?.react(Mood.happy);
    setState(() => active = i);
    later(250, () => setState(() => active = null));
    if (record) {
      rec.add(i);
      if (rec.notes.length >= 4 && !recorded) {
        recorded = true;
        sv.settings.recordActivity(gameInfos[GameId.music]!.statKey);
      }
    }
  }

  void _playback() {
    final tune = List<int>.of(rec.notes);
    for (var k = 0; k < tune.length; k++) {
      later(k * 450, () => _play(tune[k], record: false));
    }
  }

  @override
  Widget build(BuildContext context) => GameScaffold(
        background: const Color(0xFFFFE3F0),
        onReplay: () => sv.audio.say(VoiceLines.music),
        child: LayoutBuilder(builder: (_, box) {
          final size = ((box.maxWidth - 24) / pentatonic.length - 8).clamp(64.0, 120.0).toDouble();
          return Column(children: [
            Expanded(child: Center(child: CharacterWidget(Character.pip, key: pip, size: 170, reducedMotion: reduced))),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              for (var i = 0; i < pentatonic.length; i++)
                Semantics(
                  button: true, label: s('a11y_note'),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _play(i),
                    child: AnimatedScale(
                      scale: active == i ? 1.25 : 1,
                      duration: animMs(context, 180),
                      child: ArtWidget(ArtId.flower, size: size, tint: noteColors[i]),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              BigTap(label: s('a11y_playback'), size: 84, onTap: rec.notes.isEmpty ? null : _playback,
                  child: const Icon(Icons.play_arrow_rounded, size: 56, color: Palette.green)),
              const SizedBox(width: 16),
              BigTap(label: s('a11y_clear'), size: 84, onTap: () => setState(rec.clear),
                  child: const Icon(Icons.refresh_rounded, size: 48, color: Palette.ink)),
            ]),
            const SizedBox(height: 8),
          ]);
        }),
      );
}
