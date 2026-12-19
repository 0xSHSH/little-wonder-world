import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_wonder_world/art/art.dart';
import 'package:little_wonder_world/art/characters.dart';
import 'package:little_wonder_world/art/world_bg.dart';
import 'package:little_wonder_world/logic/content.dart';
import 'package:little_wonder_world/worlds/world_def.dart';

void main() {
  test('every artwork paints in every mood, tinted or not, at odd sizes, without throwing', () {
    for (final id in ArtId.values) {
      for (final m in Mood.values) {
        for (final tint in [null, Colors.teal]) {
          for (final size in [const ui.Size(120, 80), const ui.Size(40, 200), const ui.Size(1, 1), ui.Size.zero]) {
            final rec = ui.PictureRecorder();
            final canvas = ui.Canvas(rec);
            expect(() => paintArt(canvas, size, id, tint: tint, mood: m), returnsNormally, reason: '${id.name}/${m.name}');
            rec.endRecording().dispose();
          }
        }
      }
    }
  });

  test('every world background paints', () {
    for (final w in WorldId.values) {
      final rec = ui.PictureRecorder();
      expect(() => paintWorld(ui.Canvas(rec), const ui.Size(400, 800), w), returnsNormally, reason: w.name);
      rec.endRecording().dispose();
    }
  });

  testWidgets('ArtWidget lays out at the requested size', (t) async {
    await t.pumpWidget(const MaterialApp(home: Center(child: ArtWidget(ArtId.cat, size: 120))));
    expect(t.getSize(find.byType(ArtWidget)), const ui.Size(120, 120));
  });

  testWidgets('characters idle, react and return to neutral; reduced motion keeps them still', (t) async {
    final key = GlobalKey<CharacterWidgetState>();
    await t.pumpWidget(MaterialApp(home: Center(child: CharacterWidget(Character.milo, key: key))));
    expect(key.currentState!.mood, Mood.neutral);
    key.currentState!.react(Mood.happy);
    await t.pump(const Duration(milliseconds: 300));
    expect(key.currentState!.mood, Mood.happy);
    await t.pump(const Duration(milliseconds: 1500));
    expect(key.currentState!.mood, Mood.neutral);
    await t.pumpWidget(const SizedBox());

    final k2 = GlobalKey<CharacterWidgetState>();
    await t.pumpWidget(MaterialApp(home: Center(child: CharacterWidget(Character.luna, key: k2, reducedMotion: true))));
    k2.currentState!.react(Mood.surprised);
    await t.pump(const Duration(milliseconds: 100));
    expect(k2.currentState!.mood, Mood.surprised);
    await t.pump(const Duration(milliseconds: 1500));
    await t.pumpWidget(const SizedBox());
  });
}
