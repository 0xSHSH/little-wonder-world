import 'dart:math';
import 'dart:ui' show Canvas, Color, Offset, Size;
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/animation.dart' show Curves;
import '../art/art.dart';
import '../art/world_bg.dart';
import '../audio/audio_service.dart';
import '../logic/content.dart';
import '../logic/rounds.dart';
import '../worlds/world_def.dart';

/// One Flame game drives all five free-play worlds. Worlds are plain scripts (see _meadow etc.)
/// that add Props with closures, so adding a world means adding a function, not a new engine.
/// No goals and no failure states in free play; every tap/drag reacts immediately.
class WorldGame extends FlameGame {
  WorldGame({required this.worldId, required this.audio, required this.reducedMotion});
  /// Named worldId because FlameGame already has a member called `world`.
  final WorldId worldId;
  final AudioService audio;
  final bool reducedMotion;
  final Random rng = Random();
  final List<DragProp> stamps = [];
  double playTime = 0;
  int selectedStamp = 0;

  @override
  Color backgroundColor() => const Color(0xFF000000);

  @override
  Future<void> onLoad() async {
    final bg = WorldBackground(worldId, onTapAt: worldId == WorldId.creative || worldId == WorldId.ocean ? _backgroundTap : null);
    add(bg);
    switch (worldId) {
      case WorldId.meadow:
        _meadow(this);
      case WorldId.forest:
        _forest(this);
      case WorldId.ocean:
        _ocean(this);
      case WorldId.space:
        _space(this);
      case WorldId.creative:
        _creative(this);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    playTime += dt;
  }

  void _backgroundTap(Vector2 p) {
    if (worldId == WorldId.ocean) {
      bubbleAt(p);
    } else if (worldId == WorldId.creative && p.y < size.y * .84) {
      placeStamp(p);
    }
  }

  // ---------- shared behaviours ----------
  void pulse(Prop p) {
    if (reducedMotion) return;
    p.add(ScaleEffect.by(Vector2.all(1.25), EffectController(duration: .15, reverseDuration: .15)));
  }

  void hop(Prop p) {
    if (reducedMotion) return;
    p.add(MoveByEffect(Vector2(0, -30), EffectController(duration: .18, reverseDuration: .18)));
  }

  /// Character reaction: mood change (always), hop (unless reduced motion), wordless voice.
  void react(Prop p, Mood m, Character? who) {
    p.mood = m;
    hop(p);
    if (who != null) audio.character(who, m);
    add(TimerComponent(period: 1.4, removeOnFinish: true, onTick: () => p.mood = Mood.neutral));
  }

  void wander(Prop p, double dx, double dy, double secs) {
    if (reducedMotion) return;
    p.add(SequenceEffect([
      MoveByEffect(Vector2(dx, dy), EffectController(duration: secs, curve: Curves.easeInOut)),
      MoveByEffect(Vector2(-dx, -dy), EffectController(duration: secs, curve: Curves.easeInOut)),
    ], infinite: true));
  }

  void moveTo(Prop p, Vector2 to, double secs) {
    p.removeAll(p.children.query<MoveToEffect>().toList());
    p.add(MoveToEffect(to, EffectController(duration: reducedMotion ? .01 : secs, curve: Curves.easeInOut)));
  }

  void bubbleAt(Vector2 at) {
    audio.sfx('bubble');
    final b = Prop(ArtId.bubble, at.clone(), 64, onTap: (p) {
      audio.sfx('pop');
      p.removeFromParent();
    });
    add(b);
    if (!reducedMotion) {
      b.add(MoveByEffect(Vector2(0, -size.y * .6), EffectController(duration: 5)));
      b.add(RemoveEffect(delay: 5));
    }
  }

  void placeStamp(Vector2 at) {
    const arts = [ArtId.star, ArtId.flower, ArtId.tree, ArtId.butterfly, ArtId.house, ArtId.cat];
    if (stamps.length >= 24) stamps.removeAt(0).removeFromParent();
    final s = DragProp(arts[selectedStamp % arts.length], at.clone(), 90, onTap: (p) {
      pulse(p);
      audio.sfx('pop');
    });
    stamps.add(s);
    add(s);
    pulse(s);
    audio.sfx('pop');
  }

  void clearStamps() {
    for (final s in stamps) {
      s.removeFromParent();
    }
    stamps.clear();
    audio.sfx('whoosh');
  }
}

class WorldBackground extends PositionComponent with TapCallbacks {
  WorldBackground(this.worldId, {this.onTapAt}) : super(priority: -100);
  final WorldId worldId;
  final void Function(Vector2)? onTapAt;
  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void render(Canvas canvas) => paintWorld(canvas, Size(size.x, size.y), worldId);
  @override
  void onTapUp(TapUpEvent event) => onTapAt?.call(event.localPosition);
}

/// A tappable piece of art. Hit area is deliberately larger than the drawing.
class Prop extends PositionComponent with TapCallbacks {
  Prop(this.art, Vector2 pos, double dim, {this.tint, this.mood = Mood.neutral, this.onTap, this.tag})
      : super(position: pos, size: Vector2.all(dim), anchor: Anchor.center);
  ArtId art;
  Color? tint;
  Mood mood;
  final void Function(Prop)? onTap;
  final String? tag;

  @override
  void render(Canvas canvas) => paintArt(canvas, Size(size.x, size.y), art, tint: tint, mood: mood);
  @override
  bool containsLocalPoint(Vector2 point) => point.x > -24 && point.y > -24 && point.x < size.x + 24 && point.y < size.y + 24;
  @override
  void onTapUp(TapUpEvent event) => onTap?.call(this);
}

class DragProp extends Prop with DragCallbacks {
  DragProp(ArtId art, Vector2 pos, double dim,
      {Color? tint, Mood mood = Mood.neutral, void Function(Prop)? onTap, String? tag, this.onMove, this.onDrop})
      : super(art, pos, dim, tint: tint, mood: mood, onTap: onTap, tag: tag) {
    home = pos.clone();
  }
  late final Vector2 home;
  final void Function(DragProp)? onMove, onDrop;

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    priority = 50;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    position += event.localDelta;
    onMove?.call(this);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    priority = 1;
    onDrop?.call(this);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    priority = 1;
  }
}

class FlowerProp extends Prop {
  FlowerProp(Vector2 pos, double dim, {void Function(Prop)? onTap}) : super(ArtId.sprout, pos, dim, onTap: onTap);
  final FlowerGrowth growth = FlowerGrowth();
}

// ============================ worlds ============================

void _meadow(WorldGame g) {
  final w = g.size.x, h = g.size.y;
  final sun = Prop(ArtId.sun, Vector2(w * .2, h * .13), 110, onTap: (p) {
    p.mood = p.mood == Mood.happy ? Mood.neutral : Mood.happy;
    g.pulse(p);
    g.audio.sfx('pop');
  });
  final pip = Prop(ArtId.bird, Vector2(w * .82, h * .34), 96, onTap: (p) => g.react(p, Mood.happy, Character.pip));
  late final Prop butterfly;
  final flowers = <FlowerProp>[];

  void flyToFlower(FlowerProp f) {
    g.moveTo(butterfly, f.position + Vector2(0, -80), 1.1);
    g.audio.sfx('flutter');
  }

  for (final fx in [.2, .5, .8]) {
    flowers.add(FlowerProp(Vector2(w * fx, h * .78), 110, onTap: (p) {
      final f = p as FlowerProp;
      if (f.growth.stage > 0) {
        g.pulse(f);
        flyToFlower(f);
      } else {
        g.audio.sfx('pop');
      }
    }));
  }
  butterfly = Prop(ArtId.butterfly, Vector2(w * .5, h * .45), 84, onTap: (p) {
    g.pulse(p);
    final grown = flowers.where((f) => f.growth.stage > 0).toList();
    final pool = grown.isEmpty ? flowers : grown;
    flyToFlower(pool[g.rng.nextInt(pool.length)]);
  });

  late final DragProp cloud;
  cloud = DragProp(ArtId.cloud, Vector2(w * .62, h * .2), 130, onTap: (p) {
    g.pulse(p);
    g.audio.sfx('boing');
  }, onMove: (c) {
    for (final f in flowers) {
      if ((f.x - c.x).abs() < 90 && c.y < f.y && f.growth.tryGrow(g.playTime)) {
        f.art = f.growth.art;
        g.pulse(f);
        g.audio.sfx('grow');
        if (!g.reducedMotion) {
          for (var i = 0; i < 3; i++) {
            final d = Prop(ArtId.drop, Vector2(c.x - 30 + i * 30, c.y + 60), 30);
            g.add(d);
            d.add(MoveByEffect(Vector2(0, 100), EffectController(duration: .8)));
            d.add(RemoveEffect(delay: .8));
          }
        }
        if (f.growth.bloomed) {
          g.moveTo(pip, f.position + Vector2(0, -90), 1.2);
          g.react(pip, Mood.surprised, Character.pip);
        }
      }
    }
  });
  for (final c in <Component>[sun, ...flowers, butterfly, pip, cloud]) {
    g.add(c);
  }
  g.wander(butterfly, 30, -20, 2.5);
}

void _forest(WorldGame g) {
  final w = g.size.x, h = g.size.y;
  const who = {'bear': Character.bobo, 'rabbit': Character.luna, 'fox': Character.milo};
  final critters = <Prop>[
    Prop(ArtId.bear, Vector2(w * .27, h * .62), 160, tag: 'bear', onTap: (p) => g.react(p, Mood.happy, who['bear'])),
    Prop(ArtId.rabbit, Vector2(w * .74, h * .68), 140, tag: 'rabbit', onTap: (p) => g.react(p, Mood.happy, who['rabbit'])),
    Prop(ArtId.fox, Vector2(w * .5, h * .46), 130, tag: 'fox', onTap: (p) => g.react(p, Mood.happy, who['fox'])),
  ];
  void wiggle(Prop p) {
    g.audio.sfx('soft');
    if (!g.reducedMotion) p.add(RotateEffect.by(.12, EffectController(duration: .15, reverseDuration: .15)));
  }

  final trees = [
    Prop(ArtId.tree, Vector2(w * .1, h * .4), 150, onTap: wiggle),
    Prop(ArtId.tree, Vector2(w * .9, h * .38), 160, onTap: wiggle),
  ];
  DragProp food(ArtId art, String id, double fx) => DragProp(art, Vector2(w * fx, h * .9), 84, tag: id, onDrop: (f) {
        Prop? near;
        for (final c in critters) {
          if (c.position.distanceTo(f.position) < 130) near = c;
        }
        if (near != null && likesFood(near.tag!, f.tag!)) {
          g.react(near, Mood.happy, who[near.tag]);
          g.audio.sfx('chime');
        } else {
          g.audio.sfx('soft');
        }
        g.moveTo(f, f.home, .4);
      });
  for (final c in <Component>[...trees, ...critters, food(ArtId.carrot, 'carrot', .2), food(ArtId.honey, 'honey', .5), food(ArtId.berry, 'berry', .8)]) {
    g.add(c);
  }
}

void _ocean(WorldGame g) {
  final w = g.size.x, h = g.size.y;
  const tints = [Palette.orange, Palette.blue, Palette.purple, Palette.yellow, Palette.pink];
  for (var i = 0; i < tints.length; i++) {
    final f = Prop(ArtId.fish, Vector2(w * (.2 + .15 * i), h * (.2 + .12 * i)), 96, tint: tints[i], onTap: (p) {
      g.audio.sfx('splash');
      if (!g.reducedMotion) p.add(MoveByEffect(Vector2(i.isEven ? 120 : -120, -20), EffectController(duration: .35, reverseDuration: .35)));
      g.bubbleAt(p.position + Vector2(0, -40));
    });
    g.add(f);
    g.wander(f, w * .25, 0, 3.0 + i * .6);
  }
  for (final fx in [.25, .6]) {
    g.add(Prop(ArtId.starfish, Vector2(w * fx, h * .93), 84, onTap: (p) {
      g.audio.sfx('twinkle');
      if (!g.reducedMotion) p.add(RotateEffect.by(2 * pi, EffectController(duration: .6)));
    }));
  }
  g.add(DragProp(ArtId.shell, Vector2(w * .82, h * .92), 84, onTap: (p) {
    g.pulse(p);
    g.audio.note(pentatonic[2]);
  }));
}

void _space(WorldGame g) {
  final w = g.size.x, h = g.size.y;
  const pos = [Offset(.15, .1), Offset(.75, .08), Offset(.4, .2), Offset(.9, .28), Offset(.1, .35), Offset(.6, .38), Offset(.3, .5), Offset(.82, .5)];
  for (var i = 0; i < pos.length; i++) {
    final s = Prop(ArtId.star, Vector2(w * pos[i].dx, h * pos[i].dy), 70, onTap: (p) {
      g.pulse(p);
      g.audio.note(pentatonic[i % pentatonic.length] + 12);
    });
    g.add(s);
    if (!g.reducedMotion) {
      s.add(ScaleEffect.by(Vector2.all(1.12), EffectController(duration: 2.5 + i * .3, reverseDuration: 2.5 + i * .3, infinite: true)));
    }
  }
  const cols = [Palette.purple, Palette.orange, Palette.green, Palette.pink, Palette.blue];
  for (final (fx, fy) in [(.28, .66), (.74, .7)]) {
    var k = 0;
    g.add(Prop(ArtId.planet, Vector2(w * fx, h * fy), 120, tint: cols[0], onTap: (p) {
      k = (k + 1) % cols.length;
      p.tint = cols[k];
      g.pulse(p);
      g.audio.sfx('pop');
    }));
  }
  g.add(Prop(ArtId.moon, Vector2(w * .5, h * .56), 90, onTap: (p) {
    g.pulse(p);
    g.audio.note(pentatonic[0]);
  }));
  g.add(DragProp(ArtId.rocket, Vector2(w * .5, h * .86), 130, onTap: (p) {
    g.audio.sfx('whoosh');
    if (!g.reducedMotion) p.add(MoveByEffect(Vector2(0, -160), EffectController(duration: .7, reverseDuration: .7)));
  }, onDrop: (_) => g.audio.sfx('whoosh')));
}

void _creative(WorldGame g) {
  final w = g.size.x, h = g.size.y;
  const arts = [ArtId.star, ArtId.flower, ArtId.tree, ArtId.butterfly, ArtId.house, ArtId.cat];
  final palette = <Prop>[];
  for (var i = 0; i < arts.length; i++) {
    palette.add(Prop(arts[i], Vector2(w * (.1 + .16 * i), h * .93), 76, onTap: (p) {
      g.selectedStamp = i;
      for (final q in palette) {
        q.scale = Vector2.all(q == p ? 1.3 : 1.0);
      }
      g.audio.sfx('pop');
    }));
  }
  palette.first.scale = Vector2.all(1.3);
  for (final p in palette) {
    g.add(p);
  }
}
