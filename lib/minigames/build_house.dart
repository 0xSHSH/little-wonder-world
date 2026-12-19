import 'dart:math';
import 'package:flutter/material.dart';
import '../art/art.dart';
import '../audio/voice_lines.dart';
import '../logic/rounds.dart';
import '../ui/common.dart';
import '../worlds/world_def.dart';

/// Open-ended building: pieces snap into place, trees and flowers go anywhere. No failure state.
class BuildHouseGame extends StatefulWidget {
  const BuildHouseGame({super.key});
  @override
  State<BuildHouseGame> createState() => _BuildHouseGameState();
}

class _BuildHouseGameState extends State<BuildHouseGame> with GameBase {
  final HouseBuild house = HouseBuild();
  final GlobalKey _scene = GlobalKey();
  bool recorded = false;
  static const _tray = [ArtId.roof, ArtId.door, ArtId.window, ArtId.tree, ArtId.flower];
  static const _feedback = 96.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    initOnce(1);
  }

  @override
  void onInit() => later(350, () => sv.audio.say(VoiceLines.build));

  void _drop(ArtId art, Offset globalTopLeft) {
    final box = _scene.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final centre = box.globalToLocal(globalTopLeft + const Offset(_feedback / 2, _feedback / 2));
    final norm = Offset(centre.dx / box.size.width, centre.dy / box.size.height);
    final ok = house.place(art, norm);
    sv.audio.sfx(ok ? 'pop' : 'soft');
    if (ok && house.complete && !recorded) {
      recorded = true;
      sv.settings.recordActivity(gameInfos[GameId.house]!.statKey);
      sv.audio.sfx('chime');
      sv.audio.say(VoiceLines.buildDone);
    }
    setState(() {});
  }

  void _reset() => setState(() {
        house.reset();
        recorded = false;
      });

  @override
  Widget build(BuildContext context) => GameScaffold(
        background: const Color(0xFFFFE3F0),
        onReplay: () => sv.audio.say(VoiceLines.build),
        child: Column(children: [
            Expanded(
              child: LayoutBuilder(builder: (_, inner) {
                final side = min(inner.maxWidth, inner.maxHeight);
                return Center(
                child: SizedBox(
                  width: side, height: side,
                  child: DragTarget<ArtId>(
                    onWillAcceptWithDetails: (_) => true,
                    onAcceptWithDetails: (d) => _drop(d.data, d.offset),
                    builder: (_, __, ___) => Container(
                      key: _scene,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            colors: [Color(0xFFBFE9FF), Color(0xFFBFE9FF), Color(0xFF8FD694)], stops: [0, .62, .62]),
                      ),
                      child: Stack(children: [
                        Positioned(left: side * .14, top: side * .48, width: side * .72, height: side * .44,
                            child: Container(decoration: BoxDecoration(color: Palette.cream, borderRadius: BorderRadius.circular(8)))),
                        for (var i = 0; i < houseSlots.length; i++) _slot(i, side),
                        for (final (art, p) in house.extras)
                          Positioned(left: p.dx * side - 40, top: p.dy * side - 40, child: ArtWidget(art, size: 80)),
                      ]),
                    ),
                  ),
                ),
              );
              }),
            ),
            Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, children: [
              for (final art in _tray) _piece(art),
              BigTap(label: s('a11y_clear'), size: 72, onTap: _reset, child: const Icon(Icons.refresh_rounded, size: 40, color: Palette.ink)),
            ]),
            const SizedBox(height: 8),
          ]),
      );

  Widget _slot(int i, double side) {
    final sl = houseSlots[i];
    final size = sl.size * side;
    return Positioned(
      left: sl.center.dx * side - size / 2, top: sl.center.dy * side - size / 2, width: size, height: size,
      child: ArtWidget(sl.art, size: size, tint: house.filled[i] ? null : const Color(0x33000000)),
    );
  }

  Widget _piece(ArtId art) {
    final usable = house.canUse(art);
    final w = ArtWidget(art, size: 64);
    if (!usable) return Opacity(opacity: .3, child: w);
    return Draggable<ArtId>(
      data: art,
      dragAnchorStrategy: (_, __, ___) => const Offset(_feedback / 2, _feedback / 2),
      feedback: Material(color: Colors.transparent, child: ArtWidget(art, size: _feedback)),
      childWhenDragging: Opacity(opacity: .25, child: w),
      child: Padding(padding: const EdgeInsets.all(4), child: w),
    );
  }
}
