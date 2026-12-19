import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Original procedural vector artwork. No bitmap assets, so it is crisp at any size and tiny on disk.
/// Replace with commissioned art later by swapping paintArt, nothing else depends on how it is drawn.
enum ArtId {
  cat, dog, rabbit, bear, fox, frog, bird,
  carrot, bone, fish, honey, apple, banana, pear, berry,
  circle, square, triangle, rectangle,
  roof, door, window, house, tree, flower, bud, sprout,
  sun, cloud, butterfly, drop, star, planet, rocket, moon, shell, starfish, bubble, cardBack,
}

enum Mood { neutral, happy, surprised }

class Palette {
  static const red = Color(0xFFE74C3C), yellow = Color(0xFFF4C430), green = Color(0xFF3FBF6B), blue = Color(0xFF3B82F6);
  static const orange = Color(0xFFF39C4D), pink = Color(0xFFF9A8C9), pinkDeep = Color(0xFFE0607E), purple = Color(0xFF9B7BE8);
  static const brown = Color(0xFF8D6E63), cream = Color(0xFFFFF4E0), ink = Color(0xFF2B3A55), white = Color(0xFFFFFFFF);
}

Paint _f(Color c) => Paint()..color = c;
Paint _s(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
void _circle(Canvas c, double x, double y, double r, Color col) => c.drawCircle(Offset(x, y), r, _f(col));
void _oval(Canvas c, double x, double y, double w, double h, Color col) =>
    c.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h), _f(col));
void _rrect(Canvas c, double l, double t, double w, double h, double r, Color col) =>
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), Radius.circular(r)), _f(col));
void _poly(Canvas c, List<Offset> p, Color col) => c.drawPath(Path()..addPolygon(p, true), _f(col));
void _line(Canvas c, double x1, double y1, double x2, double y2, Color col, double w) =>
    c.drawLine(Offset(x1, y1), Offset(x2, y2), _s(col, w));
Path _starPath(double cx, double cy, double ro, double ri, int n) {
  final p = Path();
  for (var i = 0; i < n * 2; i++) {
    final r = i.isEven ? ro : ri;
    final a = -math.pi / 2 + i * math.pi / n;
    final x = cx + r * math.cos(a), y = cy + r * math.sin(a);
    if (i == 0) {
      p.moveTo(x, y);
    } else {
      p.lineTo(x, y);
    }
  }
  return p..close();
}

void _eyes(Canvas c, double cx, double cy, double gap, Mood m) {
  for (final dx in [-gap, gap]) {
    final x = cx + dx;
    switch (m) {
      case Mood.happy:
        c.drawArc(Rect.fromCenter(center: Offset(x, cy + 2), width: 8, height: 8), math.pi, math.pi, false, _s(Palette.ink, 2.4));
      case Mood.surprised:
        _circle(c, x, cy, 4.8, Palette.ink);
        _circle(c, x + 1.4, cy - 1.4, 1.5, Palette.white);
      case Mood.neutral:
        _circle(c, x, cy, 3.4, Palette.ink);
    }
  }
}

void _mouth(Canvas c, double cx, double y, double w, Mood m) {
  switch (m) {
    case Mood.happy:
      c.drawArc(Rect.fromCenter(center: Offset(cx, y), width: w, height: w * .8), 0, math.pi, true, _f(Palette.pinkDeep));
    case Mood.surprised:
      _oval(c, cx, y + 2, w * .35, w * .45, Palette.ink);
    case Mood.neutral:
      c.drawArc(Rect.fromCenter(center: Offset(cx, y - 1), width: w * .8, height: w * .5), .25, math.pi - .5, false, _s(Palette.ink, 2));
  }
}

/// Draws [id] centred in a square inside [size]. All coordinates below are a 100x100 design grid.
void paintArt(Canvas canvas, Size size, ArtId id, {Color? tint, Mood mood = Mood.neutral}) {
  final side = size.shortestSide;
  if (side <= 0) return;
  canvas.save();
  canvas.translate((size.width - side) / 2, (size.height - side) / 2);
  canvas.scale(side / 100);
  _draw(canvas, id, tint, mood);
  canvas.restore();
}

void _draw(Canvas c, ArtId id, Color? tint, Mood m) {
  switch (id) {
    case ArtId.cat: {
      final b = tint ?? Palette.orange;
      _poly(c, const [Offset(20, 42), Offset(24, 8), Offset(46, 26)], b);
      _poly(c, const [Offset(80, 42), Offset(76, 8), Offset(54, 26)], b);
      _poly(c, const [Offset(27, 34), Offset(28, 18), Offset(39, 28)], Palette.pink);
      _poly(c, const [Offset(73, 34), Offset(72, 18), Offset(61, 28)], Palette.pink);
      _circle(c, 50, 58, 34, b);
      _eyes(c, 50, 52, 13, m);
      _poly(c, const [Offset(47, 58), Offset(53, 58), Offset(50, 62)], Palette.pinkDeep);
      _mouth(c, 50, 66, 14, m);
      for (final d in [-1.0, 1.0]) {
        _line(c, 50 + d * 18, 62, 50 + d * 40, 57, Palette.cream, 1.6);
        _line(c, 50 + d * 18, 67, 50 + d * 40, 69, Palette.cream, 1.6);
      }
    }
    case ArtId.dog: {
      final b = tint ?? const Color(0xFFB07A4F);
      _oval(c, 19, 50, 18, 40, const Color(0xFF7A4B2A));
      _oval(c, 81, 50, 18, 40, const Color(0xFF7A4B2A));
      _circle(c, 50, 54, 32, b);
      _oval(c, 50, 68, 32, 24, Palette.cream);
      _eyes(c, 50, 46, 13, m);
      _oval(c, 50, 61, 13, 9, Palette.ink);
      _mouth(c, 50, 72, 14, m);
    }
    case ArtId.rabbit: {
      final b = tint ?? const Color(0xFFF1E9DD);
      _oval(c, 37, 24, 18, 44, b);
      _oval(c, 63, 24, 18, 44, b);
      _oval(c, 37, 26, 8, 30, Palette.pink);
      _oval(c, 63, 26, 8, 30, Palette.pink);
      _circle(c, 50, 63, 29, b);
      _eyes(c, 50, 58, 12, m);
      _poly(c, const [Offset(47, 64), Offset(53, 64), Offset(50, 68)], Palette.pinkDeep);
      _mouth(c, 50, 73, 12, m);
    }
    case ArtId.bear: {
      final b = tint ?? Palette.brown;
      _circle(c, 24, 28, 13, b);
      _circle(c, 76, 28, 13, b);
      _circle(c, 24, 28, 6.5, const Color(0xFFD7B8A0));
      _circle(c, 76, 28, 6.5, const Color(0xFFD7B8A0));
      _circle(c, 50, 56, 33, b);
      _oval(c, 50, 68, 28, 22, const Color(0xFFD7B8A0));
      _eyes(c, 50, 49, 14, m);
      _oval(c, 50, 63, 12, 8, Palette.ink);
      _mouth(c, 50, 73, 12, m);
    }
    case ArtId.fox: {
      final b = tint ?? const Color(0xFFE8782A);
      _poly(c, const [Offset(18, 44), Offset(22, 6), Offset(46, 28)], b);
      _poly(c, const [Offset(82, 44), Offset(78, 6), Offset(54, 28)], b);
      _poly(c, const [Offset(26, 36), Offset(27, 16), Offset(38, 29)], Palette.ink);
      _poly(c, const [Offset(74, 36), Offset(73, 16), Offset(62, 29)], Palette.ink);
      _circle(c, 50, 56, 32, b);
      _poly(c, const [Offset(18, 62), Offset(50, 90), Offset(82, 62), Offset(50, 70)], Palette.white);
      _eyes(c, 50, 50, 13, m);
      _circle(c, 50, 78, 4.5, Palette.ink);
      _mouth(c, 50, 70, 10, Mood.neutral);
    }
    case ArtId.frog: {
      final b = tint ?? Palette.green;
      _oval(c, 50, 64, 84, 52, b);
      _circle(c, 30, 38, 15, b);
      _circle(c, 70, 38, 15, b);
      _circle(c, 30, 38, 10, Palette.white);
      _circle(c, 70, 38, 10, Palette.white);
      _eyes(c, 50, 38, 20, m);
      _mouth(c, 50, 70, 30, m == Mood.neutral ? Mood.happy : m);
      _circle(c, 44, 56, 1.6, Palette.ink);
      _circle(c, 56, 56, 1.6, Palette.ink);
    }
    case ArtId.bird: {
      final b = tint ?? Palette.blue;
      _poly(c, const [Offset(44, 24), Offset(48, 10), Offset(52, 24)], b);
      _circle(c, 50, 55, 32, b);
      _oval(c, 50, 68, 40, 24, const Color(0xFFBFE3FF));
      _oval(c, 22, 60, 14, 28, const Color(0xFF2F66C8));
      _oval(c, 78, 60, 14, 28, const Color(0xFF2F66C8));
      _eyes(c, 50, 48, 13, m);
      _poly(c, const [Offset(43, 56), Offset(57, 56), Offset(50, 67)], Palette.orange);
      _circle(c, 33, 58, 4, Palette.pink);
      _circle(c, 67, 58, 4, Palette.pink);
    }
    case ArtId.carrot: {
      for (final x in [-8.0, 0.0, 8.0]) {
        _oval(c, 50 + x, 20 - x.abs() / 2, 9, 22, Palette.green);
      }
      _poly(c, const [Offset(34, 30), Offset(66, 30), Offset(50, 94)], tint ?? Palette.orange);
      _line(c, 42, 48, 50, 48, const Color(0xFFD9781F), 2);
      _line(c, 46, 64, 54, 64, const Color(0xFFD9781F), 2);
    }
    case ArtId.bone: {
      final b = tint ?? Palette.cream;
      _rrect(c, 22, 42, 56, 16, 8, b);
      for (final p in const [Offset(22, 40), Offset(22, 60), Offset(78, 40), Offset(78, 60)]) {
        _circle(c, p.dx, p.dy, 10, b);
      }
    }
    case ArtId.fish: {
      final b = tint ?? Palette.blue;
      _poly(c, const [Offset(68, 50), Offset(94, 30), Offset(94, 70)], b);
      _oval(c, 44, 50, 62, 40, b);
      _oval(c, 44, 58, 40, 14, Palette.white.withValues(alpha: .35));
      _circle(c, 28, 45, 5, Palette.white);
      _circle(c, 27, 45, 2.6, Palette.ink);
      _line(c, 56, 38, 56, 62, Palette.white.withValues(alpha: .5), 2);
    }
    case ArtId.honey: {
      _rrect(c, 22, 36, 56, 52, 16, tint ?? const Color(0xFFF0A020));
      _rrect(c, 28, 24, 44, 16, 6, Palette.brown);
      _oval(c, 50, 62, 26, 20, Palette.cream);
      _circle(c, 50, 60, 6, const Color(0xFFF0A020));
    }
    case ArtId.apple: {
      _line(c, 50, 30, 54, 14, Palette.brown, 4);
      _oval(c, 62, 20, 18, 9, Palette.green);
      _circle(c, 36, 58, 25, tint ?? Palette.red);
      _circle(c, 64, 58, 25, tint ?? Palette.red);
      _circle(c, 40, 50, 5, Palette.white.withValues(alpha: .35));
    }
    case ArtId.banana: {
      c.drawArc(const Rect.fromLTWH(10, 4, 80, 90), .45, 2.3, false, _s(tint ?? Palette.yellow, 20));
      c.drawArc(const Rect.fromLTWH(10, 4, 80, 90), .45, 2.3, false, _s(const Color(0xFFD9A800), 2.5));
    }
    case ArtId.pear: {
      final b = tint ?? Palette.green;
      _circle(c, 50, 66, 27, b);
      _circle(c, 50, 38, 17, b);
      _line(c, 50, 24, 54, 10, Palette.brown, 4);
      _oval(c, 63, 14, 16, 8, const Color(0xFF2E8B57));
      _circle(c, 42, 62, 5, Palette.white.withValues(alpha: .3));
    }
    case ArtId.berry: {
      final b = tint ?? Palette.blue;
      _circle(c, 36, 64, 18, b);
      _circle(c, 64, 64, 18, b);
      _circle(c, 50, 40, 18, b);
      _oval(c, 50, 18, 24, 10, Palette.green);
      for (final p in const [Offset(30, 58), Offset(58, 58), Offset(44, 34)]) {
        _circle(c, p.dx, p.dy, 3.5, Palette.white.withValues(alpha: .4));
      }
    }
    case ArtId.circle: {
      _circle(c, 50, 50, 42, tint ?? Palette.red);
    }
    case ArtId.square: {
      _rrect(c, 12, 12, 76, 76, 8, tint ?? Palette.blue);
    }
    case ArtId.triangle: {
      _poly(c, const [Offset(50, 8), Offset(94, 88), Offset(6, 88)], tint ?? Palette.yellow);
    }
    case ArtId.rectangle: {
      _rrect(c, 4, 26, 92, 48, 8, tint ?? Palette.green);
    }
    case ArtId.roof: {
      _poly(c, const [Offset(4, 70), Offset(50, 14), Offset(96, 70)], tint ?? Palette.red);
      _rrect(c, 4, 64, 92, 10, 4, const Color(0xFFB83A2E));
    }
    case ArtId.door: {
      _rrect(c, 28, 8, 44, 86, 10, tint ?? Palette.brown);
      _circle(c, 62, 54, 4, Palette.yellow);
    }
    case ArtId.window: {
      _rrect(c, 10, 10, 80, 80, 10, const Color(0xFFBFE3FF));
      _line(c, 50, 14, 50, 86, Palette.cream, 5);
      _line(c, 14, 50, 86, 50, Palette.cream, 5);
    }
    case ArtId.house: {
      _rrect(c, 14, 46, 72, 44, 4, tint ?? Palette.cream);
      _poly(c, const [Offset(6, 50), Offset(50, 10), Offset(94, 50)], Palette.red);
      _rrect(c, 42, 62, 16, 28, 4, Palette.brown);
    }
    case ArtId.tree: {
      _rrect(c, 43, 54, 14, 40, 4, Palette.brown);
      _circle(c, 50, 34, 28, tint ?? Palette.green);
      _circle(c, 30, 52, 18, tint ?? Palette.green);
      _circle(c, 70, 52, 18, tint ?? Palette.green);
    }
    case ArtId.flower: {
      _line(c, 50, 50, 50, 94, Palette.green, 5);
      _oval(c, 38, 80, 16, 8, Palette.green);
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5 - math.pi / 2;
        _circle(c, 50 + 20 * math.cos(a), 36 + 20 * math.sin(a), 13, tint ?? Palette.pink);
      }
      _circle(c, 50, 36, 10, Palette.yellow);
    }
    case ArtId.bud: {
      _line(c, 50, 50, 50, 94, Palette.green, 5);
      _oval(c, 38, 80, 16, 8, Palette.green);
      _oval(c, 50, 42, 24, 30, tint ?? Palette.pink);
      _poly(c, const [Offset(38, 52), Offset(50, 64), Offset(62, 52)], Palette.green);
    }
    case ArtId.sprout: {
      _line(c, 50, 58, 50, 94, Palette.green, 5);
      _oval(c, 38, 56, 24, 12, Palette.green);
      _oval(c, 62, 50, 24, 12, const Color(0xFF2E8B57));
      _oval(c, 50, 95, 36, 8, Palette.brown);
    }
    case ArtId.sun: {
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        _line(c, 50 + 32 * math.cos(a), 50 + 32 * math.sin(a), 50 + 44 * math.cos(a), 50 + 44 * math.sin(a), tint ?? Palette.yellow, 6);
      }
      _circle(c, 50, 50, 28, tint ?? Palette.yellow);
      _eyes(c, 50, 46, 10, m);
      _mouth(c, 50, 58, 14, m == Mood.neutral ? Mood.happy : m);
    }
    case ArtId.cloud: {
      final b = tint ?? Palette.white;
      _circle(c, 30, 60, 18, b);
      _circle(c, 52, 48, 24, b);
      _circle(c, 74, 60, 18, b);
      _rrect(c, 22, 58, 62, 22, 11, b);
      _eyes(c, 52, 58, 10, m);
      _mouth(c, 52, 68, 10, m == Mood.neutral ? Mood.happy : m);
    }
    case ArtId.butterfly: {
      final b = tint ?? Palette.orange;
      _circle(c, 28, 36, 22, b);
      _circle(c, 72, 36, 22, b);
      _circle(c, 34, 68, 15, Palette.pink);
      _circle(c, 66, 68, 15, Palette.pink);
      _circle(c, 28, 36, 8, Palette.white.withValues(alpha: .5));
      _circle(c, 72, 36, 8, Palette.white.withValues(alpha: .5));
      _rrect(c, 46, 26, 8, 52, 4, Palette.ink);
      _line(c, 48, 28, 40, 12, Palette.ink, 2);
      _line(c, 52, 28, 60, 12, Palette.ink, 2);
    }
    case ArtId.drop: {
      _poly(c, const [Offset(50, 8), Offset(30, 54), Offset(70, 54)], tint ?? Palette.blue);
      _circle(c, 50, 64, 22, tint ?? Palette.blue);
    }
    case ArtId.star: {
      c.drawPath(_starPath(50, 54, 44, 19, 5), _f(tint ?? Palette.yellow));
      c.drawPath(_starPath(50, 54, 44, 19, 5), _s(const Color(0xFFE0A800), 2));
    }
    case ArtId.planet: {
      _circle(c, 50, 50, 28, tint ?? Palette.purple);
      _circle(c, 42, 42, 6, Palette.white.withValues(alpha: .25));
      c.save();
      c.translate(50, 50);
      c.rotate(-.4);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 94, height: 24), _s(Palette.cream, 5));
      c.restore();
    }
    case ArtId.rocket: {
      _poly(c, const [Offset(30, 62), Offset(10, 90), Offset(36, 80)], Palette.red);
      _poly(c, const [Offset(70, 62), Offset(90, 90), Offset(64, 80)], Palette.red);
      _poly(c, const [Offset(42, 82), Offset(50, 99), Offset(58, 82)], Palette.orange);
      _oval(c, 50, 52, 36, 72, tint ?? Palette.white);
      _poly(c, const [Offset(33, 28), Offset(50, 2), Offset(67, 28)], Palette.red);
      _circle(c, 50, 46, 10, Palette.cream);
      _circle(c, 50, 46, 7, Palette.blue);
    }
    case ArtId.moon: {
      final p = Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: const Offset(50, 50), radius: 38)),
          Path()..addOval(Rect.fromCircle(center: const Offset(68, 42), radius: 32)));
      c.drawPath(p, _f(tint ?? const Color(0xFFFFE9A8)));
    }
    case ArtId.shell: {
      c.drawArc(Rect.fromCircle(center: const Offset(50, 64), radius: 40), math.pi, math.pi, true, _f(tint ?? Palette.pink));
      for (var i = 1; i < 5; i++) {
        final a = math.pi + i * math.pi / 5;
        _line(c, 50, 64, 50 + 38 * math.cos(a), 64 + 38 * math.sin(a), Palette.white.withValues(alpha: .6), 2);
      }
      _rrect(c, 40, 62, 20, 14, 5, const Color(0xFFD98BA8));
    }
    case ArtId.starfish: {
      c.drawPath(_starPath(50, 52, 46, 22, 5), _f(tint ?? Palette.orange));
      for (final p in const [Offset(50, 30), Offset(36, 54), Offset(64, 54), Offset(50, 62)]) {
        _circle(c, p.dx, p.dy, 2.6, Palette.white.withValues(alpha: .6));
      }
    }
    case ArtId.bubble: {
      _circle(c, 50, 50, 40, Palette.white.withValues(alpha: .22));
      c.drawCircle(const Offset(50, 50), 40, _s(const Color(0xFF9AD7FF), 4));
      c.drawArc(Rect.fromCircle(center: const Offset(50, 50), radius: 28), 3.6, 1.0, false, _s(Palette.white, 4));
    }
    case ArtId.cardBack: {
      _rrect(c, 6, 6, 88, 88, 18, tint ?? Palette.purple);
      c.drawPath(_starPath(50, 52, 24, 10, 5), _f(Palette.cream));
    }
  }
}

class ArtWidget extends StatelessWidget {
  const ArtWidget(this.art, {super.key, this.size = 96, this.tint, this.mood = Mood.neutral});
  final ArtId art;
  final double size;
  final Color? tint;
  final Mood mood;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: SizedBox(width: size, height: size, child: CustomPaint(painter: _ArtPainter(art, tint, mood))));
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.art, this.tint, this.mood);
  final ArtId art;
  final Color? tint;
  final Mood mood;
  @override
  void paint(Canvas canvas, Size size) => paintArt(canvas, size, art, tint: tint, mood: mood);
  @override
  bool shouldRepaint(_ArtPainter o) => o.art != art || o.tint != tint || o.mood != mood;
}
