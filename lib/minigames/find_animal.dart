import 'package:flutter/material.dart';
import '../audio/voice_lines.dart';
import '../logic/content.dart';
import '../logic/rounds.dart';
import '../ui/common.dart';
import '../worlds/world_def.dart';

/// "Can you find the cat?" Voice + caption. Wrong taps only wobble; after two, the answer pulses.
class FindAnimalGame extends StatefulWidget {
  const FindAnimalGame({super.key});
  @override
  State<FindAnimalGame> createState() => _FindAnimalGameState();
}

class _FindAnimalGameState extends State<FindAnimalGame> with GameBase {
  late FindRound round;
  String? wobble, lastTarget;
  bool solved = false;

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
    round = makeFindRound(rng, runner.level, avoid: lastTarget);
    lastTarget = round.target.id;
    solved = false;
  }

  void _ask() => sv.audio.say(VoiceLines.find(round.target));

  void _pick(AnimalInfo a) {
    if (solved || finished) return;
    if (a.id == round.target.id) {
      solved = true;
      runner.solved();
      sv.audio.sfx('chime');
      sv.audio.say(VoiceLines.yesAnimal(a));
      setState(() {});
      later(2400, _advance);
    } else {
      runner.mistake();
      sv.audio.sfx('soft');
      setState(() => wobble = a.id);
      later(400, () => setState(() => wobble = null));
    }
  }

  void _advance() {
    if (runner.done) {
      finishGame(GameId.find);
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
            ? RestCard(character: Character.luna, onAgain: _again)
            : LayoutBuilder(builder: (_, box) {
                final size = tileSize(box);
                return Center(
                  child: SingleChildScrollView(
                    child: Wrap(spacing: 16, runSpacing: 16, alignment: WrapAlignment.center, children: [
                      for (final a in round.options)
                        ArtTile(
                          art: a.art, size: size, label: s(a.nameKey),
                          wobble: wobble == a.id && !reduced,
                          hint: runner.needsHint && a.id == round.target.id && !solved && !reduced,
                          solved: solved && a.id == round.target.id,
                          onTap: () => _pick(a),
                        ),
                    ]),
                  ),
                );
              }),
      );
}
