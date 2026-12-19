import 'package:flutter/material.dart';
import '../art/art.dart';
import '../audio/voice_lines.dart';
import '../logic/content.dart';
import '../logic/rounds.dart';
import '../ui/common.dart';
import '../worlds/world_def.dart';

/// Very simple memory: 2-4 pairs. No timer, no penalty. A mismatch flips back by itself after a
/// pause, or immediately when the child taps another card.
class MemoryFriendsGame extends StatefulWidget {
  const MemoryFriendsGame({super.key});
  @override
  State<MemoryFriendsGame> createState() => _MemoryFriendsGameState();
}

class _MemoryFriendsGameState extends State<MemoryFriendsGame> with GameBase {
  late MemoryBoard board;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    initOnce(2);
  }

  @override
  void onInit() {
    _newRound();
    later(350, () => sv.audio.say(VoiceLines.memory));
  }

  void _newRound() {
    final ids = ([...animals]..shuffle(rng)).take(memoryPairs(runner.level)).map((a) => a.id).toList();
    board = MemoryBoard(ids, rng);
  }

  void _tap(int i) {
    if (finished) return;
    final r = board.flip(i);
    if (r == FlipResult.ignored) return;
    sv.audio.sfx('pop');
    if (r == FlipResult.mismatch) {
      runner.mistake();
      later(1100, () => setState(board.resolve));
    } else if (r == FlipResult.matched) {
      sv.audio.sfx('chime');
      sv.audio.say(VoiceLines.memoryMatch);
      if (board.complete) {
        runner.solved();
        later(1800, _advance);
      }
    }
    setState(() {});
  }

  void _advance() {
    if (runner.done) {
      finishGame(GameId.memory);
      sv.audio.say(VoiceLines.great);
      setState(() {});
    } else {
      setState(_newRound);
      sv.audio.say(VoiceLines.memory);
    }
  }

  void _again() {
    runner.restart();
    finished = false;
    setState(_newRound);
  }

  @override
  Widget build(BuildContext context) => GameScaffold(
        background: const Color(0xFFCFEFD0),
        onReplay: finished ? null : () => sv.audio.say(VoiceLines.memory),
        child: finished
            ? RestCard(character: Character.luna, onAgain: _again)
            : LayoutBuilder(builder: (_, box) {
                final n = board.cards.length;
                final cols = n <= 4 ? 2 : (n <= 6 ? 3 : 4);
                final rows = (n / cols).ceil();
                final size = ((box.maxWidth - 24) / cols - 12).clamp(80.0, 150.0).toDouble();
                final fit = (box.maxHeight / rows - 12).clamp(80.0, 150.0).toDouble();
                final card = size < fit ? size : fit;
                return Center(
                  child: Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
                    for (var i = 0; i < n; i++)
                      SizedBox(
                        width: card, height: card,
                        child: _card(i, card),
                      ),
                  ]),
                );
              }),
      );

  Widget _card(int i, double card) {
    final st = board.state[i];
    final up = st != CardState.down;
    final animal = animalById(board.cards[i]);
    return Semantics(
      button: true, label: up ? s(animal.nameKey) : s('a11y_card'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tap(i),
        child: AnimatedSwitcher(
          duration: animMs(context, 250),
          child: Container(
            key: ValueKey('card$i-$up'),
            decoration: BoxDecoration(
              color: up ? Colors.white : Palette.purple,
              borderRadius: BorderRadius.circular(card * .2),
              border: Border.all(color: st == CardState.matched ? Palette.green : Colors.white, width: 4),
            ),
            child: Center(child: ArtWidget(up ? animal.art : ArtId.cardBack, size: card * .8)),
          ),
        ),
      ),
    );
  }
}
