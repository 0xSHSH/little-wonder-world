import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../worlds/world_def.dart';

/// Procedural backgrounds for each world (soft gradients, gentle shapes, no flashing).
void paintWorld(Canvas c, Size s, WorldId w) {
  Paint grad(List<Color> cols, [Alignment a = Alignment.topCenter, Alignment b = Alignment.bottomCenter]) =>
      Paint()..shader = LinearGradient(begin: a, end: b, colors: cols).createShader(Offset.zero & s);
  final r = Offset.zero & s;
  switch (w) {
    case WorldId.meadow: {
      c.drawRect(r, grad(const [Color(0xFF9AD8FF), Color(0xFFE6F7FF)]));
      for (final x in [.15, .6, 1.0]) {
        c.drawCircle(Offset(s.width * x, s.height * .86), s.width * .55, Paint()..color = const Color(0xFF8FD694));
      }
      c.drawRect(Rect.fromLTWH(0, s.height * .78, s.width, s.height * .22), Paint()..color = const Color(0xFF7CCB86));
    }
    case WorldId.forest: {
      c.drawRect(r, grad(const [Color(0xFFCFEFD0), Color(0xFF8FCB9B)]));
      for (final x in [.08, .92, .3, .72]) {
        final tx = s.width * x, ty = s.height * .55;
        c.drawRect(Rect.fromLTWH(tx - 10, ty, 20, s.height * .3), Paint()..color = const Color(0xFF8D6E63));
        for (final d in [Offset.zero, const Offset(-24, 26), const Offset(24, 26)]) {
          c.drawCircle(Offset(tx, ty - 10) + d, 42, Paint()..color = const Color(0xFF4FAE6A));
        }
      }
      c.drawRect(Rect.fromLTWH(0, s.height * .8, s.width, s.height * .2), Paint()..color = const Color(0xFF6BBF7A));
    }
    case WorldId.ocean: {
      c.drawRect(r, grad(const [Color(0xFF7FD3F5), Color(0xFF1F6FB5)]));
      for (var i = 0; i < 4; i++) {
        final p = Path()..moveTo(0, s.height * (.1 + i * .06));
        for (var x = 0.0; x <= s.width; x += 20) {
          p.lineTo(x, s.height * (.1 + i * .06) + math.sin(x / 30 + i) * 6);
        }
        c.drawPath(p, Paint()..color = Colors.white.withValues(alpha: .25)..style = PaintingStyle.stroke..strokeWidth = 3);
      }
      c.drawRect(Rect.fromLTWH(0, s.height * .88, s.width, s.height * .12), Paint()..color = const Color(0xFFF2D9A0));
    }
    case WorldId.space: {
      c.drawRect(r, grad(const [Color(0xFF14183A), Color(0xFF3B2A6E)]));
      final rnd = math.Random(7);
      for (var i = 0; i < 40; i++) {
        c.drawCircle(Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height), 1 + rnd.nextDouble() * 1.6,
            Paint()..color = Colors.white.withValues(alpha: .5 + rnd.nextDouble() * .4));
      }
      c.drawCircle(Offset(s.width * .5, s.height * 1.25), s.width * .75, Paint()..color = const Color(0xFF4B3F8F));
    }
    case WorldId.creative: {
      c.drawRect(r, grad(const [Color(0xFFFFF4E0), Color(0xFFFFE3F0)]));
      final rnd = math.Random(3);
      const cols = [Color(0xFFF9A8C9), Color(0xFFBFE3FF), Color(0xFFFFE9A8), Color(0xFFCDEFD0)];
      for (var i = 0; i < 24; i++) {
        c.drawCircle(Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height), 10 + rnd.nextDouble() * 22,
            Paint()..color = cols[i % 4].withValues(alpha: .5));
      }
    }
  }
}

class WorldBackdrop extends StatelessWidget {
  const WorldBackdrop(this.world, {super.key});
  final WorldId world;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _BgPainter(world), size: Size.infinite);
}

class _BgPainter extends CustomPainter {
  _BgPainter(this.w);
  final WorldId w;
  @override
  void paint(Canvas canvas, Size size) => paintWorld(canvas, size, w);
  @override
  bool shouldRepaint(_BgPainter o) => o.w != w;
}
