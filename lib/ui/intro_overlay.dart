import 'package:flutter/material.dart';
import '../art/art.dart';
import '../art/characters.dart';
import '../core/app_services.dart';
import '../localization/strings.dart';
import '../logic/content.dart';

/// Wordless first-launch demo: Pip shows TAP (a star pulses) then DRAG (the star slides).
/// Any touch dismisses it. With reduced motion it is a still picture.
class IntroOverlay extends StatefulWidget {
  const IntroOverlay({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  State<IntroOverlay> createState() => _IntroOverlayState();
}

class _IntroOverlayState extends State<IntroOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 6));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (!AppScope.of(context).settings.settings.reducedMotion) {
        _c.repeat();
      } else {
        _c.value = .2;
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sv = AppScope.of(context);
    return Semantics(
      button: true, label: Strings.t(sv.settings.settings.locale, 'a11y_skip'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onDone,
        child: Container(
          color: const Color(0xEEFFFFFF),
          child: SafeArea(
            child: Column(children: [
              const SizedBox(height: 24),
              CharacterWidget(Character.pip, size: 150, reducedMotion: sv.settings.settings.reducedMotion, initialMood: Mood.happy),
              Expanded(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, __) {
                    final t = _c.value;
                    final pressing = t > .12 && t < .3;
                    final drag = ((t - .5) / .4).clamp(0.0, 1.0).toDouble();
                    final x = .3 + .4 * Curves.easeInOut.transform(drag);
                    final a = Alignment(x * 2 - 1, .1);
                    return Stack(children: [
                      Align(alignment: a, child: AnimatedScale(scale: pressing ? 1.3 : 1, duration: const Duration(milliseconds: 150),
                          child: const ArtWidget(ArtId.star, size: 120))),
                      Align(alignment: a, child: Padding(padding: const EdgeInsets.only(left: 50, top: 90),
                          child: AnimatedScale(scale: pressing ? .85 : 1, duration: const Duration(milliseconds: 150),
                              child: const Icon(Icons.touch_app_rounded, size: 80, color: Palette.ink)))),
                    ]);
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
