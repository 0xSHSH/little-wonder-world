import 'package:flutter/material.dart';
import '../art/art.dart';
import '../audio/voice_lines.dart';
import '../logic/content.dart';
import '../logic/rounds.dart';
import '../ui/common.dart';
import '../worlds/world_def.dart';

/// Tap each star; the voice counts "one, two, three!". No wrong answers exist here.
class CountStarsGame extends StatefulWidget {
  const CountStarsGame({super.key});
  @override
  State<CountStarsGame> createState() => _CountStarsGameState();
}

class _CountStarsGameState extends State<CountStarsGame> with GameBase {
  late CountRound round;
  final Map<int, int> order = {}; // star index -> number said
  bool allDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    initOnce(3);
  }

  @override
  void onInit() => _newRound();

  void _newRound() {
    round = makeCountRound(rng, runner.level);
    order.clear();
    allDone = false;
  }

  void _tap(int i) {
    if (order.containsKey(i) || allDone || finished) return;
    final n = order.length + 1;
    order[i] = n;
    sv.audio.note(pentatonic[(n - 1) % pentatonic.length] + 12);
    sv.audio.say(VoiceLines.number(n.clamp(1, 10).toInt()));
    if (n == round.n) {
      allDone = true;
      runner.solved();
      later(800, () {
        sv.audio.sfx('chime');
        sv.audio.say(VoiceLines.countDone(round.n.clamp(1, 10).toInt()));
      });
      later(2800, _advance);
    }
    setState(() {});
  }

  void _advance() {
    if (runner.done) {
      finishGame(GameId.count);
      sv.audio.say(VoiceLines.great);
      setState(() {});
    } else {
      setState(_newRound);
    }
  }

  void _again() {
    runner.restart();
    finished = false;
    setState(_newRound);
  }

  @override
  Widget build(BuildContext context) => GameScaffold(
        background: const Color(0xFF3B2A6E),
        child: finished
            ? RestCard(character: Character.milo, onAgain: _again)
            : LayoutBuilder(builder: (_, box) {
                const star = 118.0;
                return Stack(children: [
                  Positioned(
                    left: 0, right: 0, top: 0,
                    child: Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
                      for (var i = 0; i < round.n; i++)
                        Icon(order.length > i ? Icons.circle : Icons.circle_outlined, color: Palette.yellow, size: 28),
                    ]),
                  ),
                  for (var i = 0; i < round.n; i++)
                    Positioned(
                      left: round.stars[i].dx * (box.maxWidth - star),
                      top: 40 + round.stars[i].dy * (box.maxHeight - star - 40),
                      child: Semantics(
                        button: true, label: order.containsKey(i) ? '${order[i]}' : s('game_count'),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _tap(i),
                          child: AnimatedScale(
                            scale: order.containsKey(i) ? 1.15 : 1,
                            duration: animMs(context, 250),
                            child: SizedBox(
                              width: star, height: star,
                              child: Stack(alignment: Alignment.center, children: [
                                ArtWidget(ArtId.star, size: star, tint: order.containsKey(i) ? const Color(0xFFFFF3B0) : null),
                                if (order.containsKey(i))
                                  Text('${order[i]}', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Palette.ink)),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    ),
                ]);
              }),
      );
}
