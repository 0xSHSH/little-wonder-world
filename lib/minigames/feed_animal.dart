import 'package:flutter/material.dart';
import '../art/art.dart';
import '../audio/voice_lines.dart';
import '../logic/content.dart';
import '../logic/rounds.dart';
import '../ui/common.dart';
import '../worlds/world_def.dart';

/// Drag the food the animal likes onto it. A wrong food only makes the animal shake its head.
class FeedAnimalGame extends StatefulWidget {
  const FeedAnimalGame({super.key});
  @override
  State<FeedAnimalGame> createState() => _FeedAnimalGameState();
}

class _FeedAnimalGameState extends State<FeedAnimalGame> with GameBase {
  late FeedRound round;
  Mood mood = Mood.neutral;
  bool solved = false, shake = false;
  String? lastAnimal;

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
    round = makeFeedRound(rng, runner.level, avoid: lastAnimal);
    lastAnimal = round.animal.id;
    mood = Mood.neutral;
    solved = false;
  }

  void _ask() => sv.audio.say(VoiceLines.feed(round.animal));

  void _feed(FoodInfo f) {
    if (solved || finished) return;
    if (likesFood(round.animal.id, f.id)) {
      solved = true;
      mood = Mood.happy;
      runner.solved();
      sv.audio.sfx('chime');
      sv.audio.say(VoiceLines.feedYes(round.animal, f));
      setState(() {});
      later(3100, _advance);
    } else {
      runner.mistake();
      sv.audio.sfx('soft');
      sv.audio.say(VoiceLines.feedNo);
      setState(() {
        shake = true;
        mood = Mood.surprised;
      });
      later(450, () => setState(() {
            shake = false;
            mood = Mood.neutral;
          }));
    }
  }

  void _advance() {
    if (runner.done) {
      finishGame(GameId.feed);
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
        background: const Color(0xFFCFEFD0),
        onReplay: finished ? null : _ask,
        child: finished
            ? RestCard(character: Character.bobo, onAgain: _again)
            : LayoutBuilder(builder: (_, box) {
                final food = ((box.maxWidth - 24) / round.options.length - 12).clamp(60.0, 130.0).toDouble();
                return Column(children: [
                  Expanded(
                    child: Center(
                      child: DragTarget<FoodInfo>(
                        onWillAcceptWithDetails: (_) => true,
                        onAcceptWithDetails: (d) => _feed(d.data),
                        builder: (ctx, cand, _) => AnimatedRotation(
                          turns: shake && !reduced ? .03 : 0,
                          duration: animMs(ctx, 120),
                          child: AnimatedScale(
                            scale: cand.isNotEmpty || solved ? 1.12 : 1,
                            duration: animMs(ctx, 250),
                            child: Semantics(label: s(round.animal.nameKey), child: ArtWidget(round.animal.art, size: 210, mood: mood)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      for (final f in round.options)
                        solved && f.id == round.animal.likes
                            ? SizedBox(width: food, height: food)
                            : Draggable<FoodInfo>(
                                data: f,
                                feedback: Material(color: Colors.transparent, child: ArtWidget(f.art, size: food * 1.2)),
                                childWhenDragging: Opacity(opacity: .25, child: ArtWidget(f.art, size: food)),
                                child: AnimatedScale(
                                  scale: runner.needsHint && f.id == round.animal.likes && !reduced ? 1.15 : 1,
                                  duration: animMs(context, 300),
                                  child: Semantics(label: s(f.nameKey), child: ArtWidget(f.art, size: food)),
                                ),
                              ),
                    ]),
                  ),
                ]);
              }),
      );
}
