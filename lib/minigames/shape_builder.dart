import 'package:flutter/material.dart';
import '../art/art.dart';
import '../audio/voice_lines.dart';
import '../logic/content.dart';
import '../logic/rounds.dart';
import '../ui/common.dart';
import '../worlds/world_def.dart';

/// Drag each shape onto its matching outline.
class ShapeBuilderGame extends StatefulWidget {
  const ShapeBuilderGame({super.key});
  @override
  State<ShapeBuilderGame> createState() => _ShapeBuilderGameState();
}

class _ShapeBuilderGameState extends State<ShapeBuilderGame> with GameBase {
  late ShapeRound round;
  final Set<String> placed = {};
  ShapeInfo? ask;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    initOnce(3);
  }

  @override
  void onInit() {
    _newRound();
    later(350, _ask);
  }

  void _newRound() {
    round = makeShapeRound(rng, runner.level);
    placed.clear();
    ask = round.tray.first;
  }

  void _ask() {
    final remaining = round.tray.where((t) => !placed.contains(t.id)).toList();
    if (remaining.isNotEmpty) {
      ask = remaining.first;
      sv.audio.say(VoiceLines.shape(ask!));
    }
  }

  void _drop(ShapeInfo slot, ShapeInfo piece) {
    if (finished || placed.contains(slot.id)) return;
    if (slot.id == piece.id) {
      placed.add(piece.id);
      sv.audio.sfx('pop');
      sv.audio.say(VoiceLines.shapeYes(piece));
      if (placed.length == round.slots.length) {
        runner.solved();
        later(900, () => sv.audio.sfx('chime'));
        later(2200, _advance);
      } else {
        later(1200, () => setState(_ask));
      }
      setState(() {});
    } else {
      runner.mistake();
      sv.audio.sfx('soft');
      setState(() {});
    }
  }

  void _advance() {
    if (runner.done) {
      finishGame(GameId.shape);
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
        background: const Color(0xFF9AD7FF),
        onReplay: finished ? null : _ask,
        child: finished
            ? RestCard(character: Character.bobo, onAgain: _again)
            : LayoutBuilder(builder: (_, box) {
                final size = ((box.maxWidth - 24) / round.slots.length - 12).clamp(60.0, 140.0).toDouble();
                return Column(children: [
                  Expanded(
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      for (final slot in round.slots)
                        DragTarget<ShapeInfo>(
                          onWillAcceptWithDetails: (_) => true,
                          onAcceptWithDetails: (d) => _drop(slot, d.data),
                          builder: (ctx, cand, _) {
                            final done = placed.contains(slot.id);
                            final hint = runner.needsHint && !done && ask?.id == slot.id && !reduced;
                            return Semantics(
                              label: s('a11y_slot', args: {'shape': s(slot.nameKey)}),
                              child: AnimatedScale(
                                scale: cand.isNotEmpty || hint ? 1.12 : 1,
                                duration: animMs(ctx, 200),
                                child: SizedBox(
                                  width: size, height: size,
                                  child: ArtWidget(slot.art, size: size, tint: done ? null : const Color(0x33000000)),
                                ),
                              ),
                            );
                          },
                        ),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      for (final piece in round.tray)
                        placed.contains(piece.id)
                            ? SizedBox(width: size, height: size)
                            : Draggable<ShapeInfo>(
                                data: piece,
                                feedback: Material(color: Colors.transparent, child: ArtWidget(piece.art, size: size * 1.15)),
                                childWhenDragging: Opacity(opacity: .25, child: ArtWidget(piece.art, size: size)),
                                child: Semantics(label: s(piece.nameKey), child: ArtWidget(piece.art, size: size)),
                              ),
                    ]),
                  ),
                ]);
              }),
      );
}
