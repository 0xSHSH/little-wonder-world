import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../art/art.dart';
import '../art/characters.dart';
import '../core/app_services.dart';
import '../localization/strings.dart';
import '../logic/adaptive.dart';
import '../logic/content.dart';
import '../settings/settings.dart';
import '../worlds/world_def.dart';

/// Every interactive control is at least this big (dp). Toddler fingers are imprecise.
const kMinTouch = 96.0;

Duration animMs(BuildContext c, int ms) =>
    AppScope.of(c).settings.settings.reducedMotion ? Duration.zero : Duration(milliseconds: ms);

/// Big, labelled, forgiving button used everywhere in child mode.
class BigTap extends StatelessWidget {
  const BigTap({super.key, required this.label, required this.onTap, required this.child, this.size = kMinTouch, this.color = Colors.white});
  final String label;
  final VoidCallback? onTap;
  final Widget child;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final hc = AppScope.of(context).settings.settings.highContrast;
    return Semantics(
      button: true, enabled: onTap != null, label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Container(
            width: size, height: size,
            decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(size * .28),
              border: hc ? Border.all(width: 5, color: Colors.black) : null,
              boxShadow: const [BoxShadow(color: Color(0x22000000), offset: Offset(0, 5))],
            ),
            child: Center(child: ExcludeSemantics(child: child)),
          ),
        ),
      ),
    );
  }
}

class HomeButton extends StatelessWidget {
  const HomeButton({super.key});
  @override
  Widget build(BuildContext context) {
    final loc = AppScope.of(context).settings.settings.locale;
    return BigTap(
      label: Strings.t(loc, 'a11y_home'), size: 72,
      onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
      child: const Icon(Icons.home_rounded, size: 44, color: Palette.ink),
    );
  }
}

class ReplayButton extends StatelessWidget {
  const ReplayButton({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final loc = AppScope.of(context).settings.settings.locale;
    return BigTap(label: Strings.t(loc, 'a11y_replay'), size: 72, onTap: onTap,
        child: const Icon(Icons.volume_up_rounded, size: 44, color: Palette.ink));
  }
}

/// Full-screen game frame: background, home button, optional replay button, caption strip.
class GameScaffold extends StatelessWidget {
  const GameScaffold({super.key, required this.child, this.onReplay, this.background = const Color(0xFFBFE9FF)});
  final Widget child;
  final VoidCallback? onReplay;
  final Color background;
  @override
  Widget build(BuildContext context) {
    final sv = AppScope.of(context);
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Stack(children: [
          Positioned.fill(child: Padding(padding: const EdgeInsets.only(top: 84, bottom: 56), child: child)),
          const Positioned(top: 4, right: 4, child: HomeButton()),
          if (onReplay != null) Positioned(top: 4, left: 4, child: ReplayButton(onTap: onReplay!)),
          Positioned(
            left: 8, right: 8, bottom: 6,
            child: ValueListenableBuilder<String?>(
              valueListenable: sv.audio.caption,
              builder: (_, c, __) => Text(c ?? '', textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Palette.ink)),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Calm "great exploring" card shown after a few rounds. Children can always just go home.
class RestCard extends StatelessWidget {
  const RestCard({super.key, required this.character, required this.onAgain});
  final Character character;
  final VoidCallback onAgain;
  @override
  Widget build(BuildContext context) {
    final sv = AppScope.of(context);
    final loc = sv.settings.settings.locale;
    return Center(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CharacterWidget(character, size: 150, reducedMotion: sv.settings.settings.reducedMotion, initialMood: Mood.happy),
          Text(Strings.t(loc, 'great'), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Palette.ink)),
          Text(Strings.t(loc, 'more'), style: const TextStyle(fontSize: 20, color: Palette.ink), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Row(mainAxisSize: MainAxisSize.min, children: [
            BigTap(label: Strings.t(loc, 'a11y_again'), size: 120, onTap: onAgain,
                child: const Icon(Icons.play_arrow_rounded, size: 80, color: Palette.green)),
            const SizedBox(width: 12),
            BigTap(label: Strings.t(loc, 'a11y_home'), size: 120,
                onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Icon(Icons.home_rounded, size: 80, color: Palette.blue)),
          ]),
        ]),
      ),
    );
  }
}

/// Shared plumbing for the mini-games: services, adaptive rounds, safe timers, stats.
mixin GameBase<T extends StatefulWidget> on State<T> {
  late AppServices sv;
  late RoundsRunner runner;
  final Random rng = Random();
  bool _inited = false;
  bool finished = false;
  final List<Timer> _timers = [];

  AppSettings get cfg => sv.settings.settings;
  String get loc => cfg.locale;
  bool get reduced => cfg.reducedMotion;
  String s(String key, {Map<String, String> args = const {}}) => Strings.t(loc, key, args: args);

  /// Call from didChangeDependencies.
  void initOnce(int totalRounds) {
    if (_inited) return;
    _inited = true;
    sv = AppScope.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => sv.audio.clearCaption());
    runner = RoundsRunner(total: totalRounds, adaptive: AdaptiveLevel.fromSetting(cfg.difficulty));
    onInit();
  }

  void onInit();

  void later(int ms, VoidCallback f) {
    _timers.add(Timer(Duration(milliseconds: ms), () {
      if (mounted) f();
    }));
  }

  void finishGame(GameId id) {
    sv.settings.recordActivity(gameInfos[id]!.statKey);
    finished = true;
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }
}

/// Large tappable card with artwork. Wobbles gently when wrong, pulses as a hint, grows when right.
class ArtTile extends StatelessWidget {
  const ArtTile({super.key, required this.art, required this.label, required this.size, required this.onTap,
      this.tint, this.mood = Mood.neutral, this.wobble = false, this.hint = false, this.solved = false});
  final ArtId art;
  final String label;
  final double size;
  final VoidCallback onTap;
  final Color? tint;
  final Mood mood;
  final bool wobble, hint, solved;
  @override
  Widget build(BuildContext context) {
    final hc = AppScope.of(context).settings.settings.highContrast;
    return Semantics(
      button: true, label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedScale(
          scale: solved ? 1.15 : (hint ? 1.1 : 1.0),
          duration: animMs(context, 300),
          child: AnimatedRotation(
            turns: wobble ? .02 : 0,
            duration: animMs(context, 150),
            child: Container(
              width: size, height: size,
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(size * .24),
                border: Border.all(color: hint ? Palette.orange : (hc ? Colors.black : Colors.transparent), width: hint || hc ? 6 : 0),
                boxShadow: const [BoxShadow(color: Color(0x22000000), offset: Offset(0, 5))],
              ),
              child: Center(child: ArtWidget(art, size: size * .8, tint: tint, mood: mood)),
            ),
          ),
        ),
      ),
    );
  }
}

double tileSize(BoxConstraints b, {int perRow = 2, double min = 110, double max = 170}) =>
    (b.maxWidth / (perRow + .4)).clamp(min, max).toDouble();
