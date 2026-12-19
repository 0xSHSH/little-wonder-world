import 'dart:async';
import 'package:flutter/material.dart';
import '../logic/content.dart';
import 'art.dart';

/// Original character with idle bob, happy hop and surprised wobble. With reduced motion the
/// character stays still and only the face changes. Drive it with a GlobalKey<CharacterWidgetState>.
class CharacterWidget extends StatefulWidget {
  const CharacterWidget(this.character, {super.key, this.size = 140, this.reducedMotion = false, this.initialMood = Mood.neutral});
  final Character character;
  final double size;
  final bool reducedMotion;
  final Mood initialMood;
  @override
  State<CharacterWidget> createState() => CharacterWidgetState();
}

class CharacterWidgetState extends State<CharacterWidget> with TickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(vsync: this, duration: const Duration(seconds: 3));
  late final AnimationController _react = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  late Mood mood = widget.initialMood;
  Timer? _reset;

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) _idle.repeat(reverse: true);
  }

  /// Show a reaction for ~1.4 s, then return to neutral.
  void react(Mood m) {
    _reset?.cancel();
    setState(() => mood = m);
    if (!widget.reducedMotion) _react.forward(from: 0);
    _reset = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => mood = Mood.neutral);
    });
  }

  @override
  void dispose() {
    _reset?.cancel();
    _idle.dispose();
    _react.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_idle, _react]),
      builder: (_, __) {
        final bob = widget.reducedMotion ? 0.0 : (_idle.value - .5) * 8;
        final t = _react.value;
        final hop = mood == Mood.happy ? -34 * (1 - (2 * t - 1) * (2 * t - 1)) * (_react.isAnimating ? 1 : 0) : 0.0;
        final wob = mood == Mood.surprised && _react.isAnimating ? (.08 * (1 - t) * (t * 20 % 2 < 1 ? 1 : -1)) : 0.0;
        return Semantics(
          label: widget.character.name,
          child: Transform.translate(
            offset: Offset(0, bob + hop),
            child: Transform.rotate(angle: wob, child: ArtWidget(widget.character.art, size: widget.size, mood: mood)),
          ),
        );
      },
    );
  }
}
