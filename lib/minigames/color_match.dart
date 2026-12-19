import 'package:flutter/material.dart';
import '../art/art.dart';
import '../audio/voice_lines.dart';
import '../logic/content.dart';
import '../logic/rounds.dart';
import '../ui/common.dart';
import '../worlds/world_def.dart';

/// Drag the fruit into the basket of its colour. Baskets also carry a symbol (not colour alone).
class ColorMatchGame extends StatefulWidget {
  const ColorMatchGame({super.key});
  @override
  State<ColorMatchGame> createState() => _ColorMatchGameState();
}

class _ColorMatchGameState extends State<ColorMatchGame> with GameBase {
  late ColorRound round;
  bool solved = false;
  String? lastItem;
  static const _symbols = {'red': Icons.circle, 'yellow': Icons.square_rounded, 'green': Icons.change_history_rounded, 'blue': Icons.star_rounded};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    initOnce(4);
  }

  @override
  void onInit() {
    _newRound();
    later(350, _ask);
  }

  void _newRound() {
    round = makeColorRound(rng, runner.level, avoid: lastItem);
    lastItem = round.item.id;
    solved = false;
  }

  void _ask() => sv.audio.say(VoiceLines.color(round.item));

  void _drop(ColorInfo b) {
    if (solved || finished) return;
    if (b.id == round.item.colorId) {
      solved = true;
      runner.solved();
      sv.audio.sfx('chime');
      sv.audio.say(VoiceLines.colorYes(round.item));
      setState(() {});
      later(3400, _advance);
    } else {
      runner.mistake();
      sv.audio.sfx('soft');
      setState(() {}); // item stays where it was; hint may start pulsing
    }
  }

  void _advance() {
    if (runner.done) {
      finishGame(GameId.color);
      sv.audio.say(VoiceLines.great);
      setState(() {});
    } else {
      setState(_newRound);
      _ask();
    }
  }

  void _again() {
    runner.restart();
    finished = false;
    setState(_newRound);
    _ask();
  }

  @override
  Widget build(BuildContext context) => GameScaffold(
        onReplay: finished ? null : _ask,
        child: finished
            ? RestCard(character: Character.pip, onAgain: _again)
            : LayoutBuilder(builder: (_, box) {
                final bsize = ((box.maxWidth - 40) / round.baskets.length - 12).clamp(64.0, 150.0).toDouble();
                final item = round.item;
                return Column(children: [
                  Expanded(
                    child: Center(
                      child: solved
                          ? ArtWidget(item.art, size: 150)
                          : Draggable<ColorItem>(
                              data: item,
                              feedback: Material(color: Colors.transparent, child: ArtWidget(item.art, size: 170)),
                              childWhenDragging: Opacity(opacity: .25, child: ArtWidget(item.art, size: 150)),
                              child: Semantics(label: s(item.nameKey), child: ArtWidget(item.art, size: 150)),
                            ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      for (final b in round.baskets)
                        DragTarget<ColorItem>(
                          onWillAcceptWithDetails: (_) => true,
                          onAcceptWithDetails: (_) => _drop(b),
                          builder: (ctx, cand, _) {
                            final hint = runner.needsHint && b.id == item.colorId && !solved && !reduced;
                            return Semantics(
                              label: s('a11y_basket', args: {'color': s(b.nameKey)}),
                              child: AnimatedScale(
                                scale: cand.isNotEmpty || hint ? 1.12 : 1,
                                duration: animMs(ctx, 200),
                                child: Container(
                                  width: bsize, height: bsize,
                                  decoration: BoxDecoration(
                                    color: b.color, borderRadius: BorderRadius.circular(bsize * .25),
                                    border: Border.all(color: hint ? Palette.ink : Colors.white, width: hint ? 6 : 3),
                                  ),
                                  child: Icon(_symbols[b.id], color: Colors.white, size: bsize * .5),
                                ),
                              ),
                            );
                          },
                        ),
                    ]),
                  ),
                ]);
              }),
      );
}
