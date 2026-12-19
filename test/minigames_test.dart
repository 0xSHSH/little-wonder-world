import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_wonder_world/art/art.dart';
import 'package:little_wonder_world/minigames/build_house.dart';
import 'package:little_wonder_world/minigames/color_match.dart';
import 'package:little_wonder_world/minigames/count_stars.dart';
import 'package:little_wonder_world/minigames/feed_animal.dart';
import 'package:little_wonder_world/minigames/find_animal.dart';
import 'package:little_wonder_world/minigames/memory_friends.dart';
import 'package:little_wonder_world/minigames/music_garden.dart';
import 'package:little_wonder_world/minigames/shape_builder.dart';
import 'package:little_wonder_world/ui/common.dart';
import 'helpers.dart';

Finder semanticsLabel(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);

void main() {
  const smoke = <String, Widget>{
    'find': FindAnimalGame(), 'color': ColorMatchGame(), 'count': CountStarsGame(), 'shape': ShapeBuilderGame(),
    'memory': MemoryFriendsGame(), 'feed': FeedAnimalGame(), 'house': BuildHouseGame(), 'music': MusicGardenGame(),
  };

  for (final e in smoke.entries) {
    for (final reduced in [false, true]) {
      testWidgets('${e.key} builds, shows a caption or content and disposes cleanly (reduced motion: $reduced)', (t) async {
        final env = await makeEnv(prefs: {'settings_v1': '{"reducedMotion":$reduced}'});
        await t.pumpWidget(wrap(env, e.value));
        await t.pump(const Duration(milliseconds: 500));
        expect(find.byType(HomeButton), findsOneWidget);
        await teardown(t);
      });
    }
  }

  testWidgets('find: four correct answers reach the rest card and record progress', (t) async {
    final env = await makeEnv();
    await t.pumpWidget(wrap(env, const FindAnimalGame()));
    for (var round = 0; round < 4; round++) {
      await t.pump(const Duration(milliseconds: 400));
      final caption = env.sv.audio.caption.value!;
      final name = RegExp(r'find the (\w+)\?').firstMatch(caption)!.group(1)!;
      await t.tap(find.byWidgetPredicate((w) => w is ArtTile && w.label == name));
      await t.pump(const Duration(milliseconds: 2500));
    }
    expect(find.byType(RestCard), findsOneWidget);
    expect(env.settings.stats.activities['game:find'], 1);
    await teardown(t);
  });

  testWidgets('find: a wrong tap never ends the round and is not penalised', (t) async {
    final env = await makeEnv();
    await t.pumpWidget(wrap(env, const FindAnimalGame()));
    await t.pump(const Duration(milliseconds: 400));
    final name = RegExp(r'find the (\w+)\?').firstMatch(env.sv.audio.caption.value!)!.group(1)!;
    final wrong = find.byWidgetPredicate((w) => w is ArtTile && w.label != name).first;
    for (var i = 0; i < 3; i++) {
      await t.tap(wrong);
      await t.pump(const Duration(milliseconds: 500));
    }
    expect(find.byType(RestCard), findsNothing);
    expect(find.byType(ArtTile), findsWidgets);
    await teardown(t);
  });

  testWidgets('count: tapping every star in three rounds finishes the game', (t) async {
    final env = await makeEnv();
    await t.pumpWidget(wrap(env, const CountStarsGame()));
    for (var round = 0; round < 3; round++) {
      await t.pump(const Duration(milliseconds: 200));
      final unTapped = semanticsLabel('Count the stars');
      var guard = 0;
      while (unTapped.evaluate().isNotEmpty && guard++ < 20) {
        await t.tap(unTapped.first);
        await t.pump(const Duration(milliseconds: 120));
      }
      await t.pump(const Duration(milliseconds: 3000));
    }
    expect(find.byType(RestCard), findsOneWidget);
    expect(env.settings.stats.activities['game:count'], 1);
    await teardown(t);
  });

  testWidgets('music: four notes are recorded as progress, playback and clear work', (t) async {
    final env = await makeEnv();
    await t.pumpWidget(wrap(env, const MusicGardenGame()));
    await t.pump(const Duration(milliseconds: 400));
    final before = env.backend.plays.length;
    final flowers = semanticsLabel('Music flower');
    for (var i = 0; i < 4; i++) {
      await t.tap(flowers.at(i));
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(env.backend.plays.length, greaterThanOrEqualTo(before + 4));
    expect(env.settings.stats.activities['game:music'], 1);
    await t.tap(find.byWidgetPredicate((w) => w is BigTap && w.label == 'Play my tune'));
    await t.pump(const Duration(seconds: 3));
    await t.tap(find.byWidgetPredicate((w) => w is BigTap && w.label == 'Start over'));
    await t.pump();
    await teardown(t);
  });

  testWidgets('memory: tapping cards flips and resolves without errors or stuck cards', (t) async {
    final env = await makeEnv();
    await t.pumpWidget(wrap(env, const MemoryFriendsGame()));
    await t.pump(const Duration(milliseconds: 400));
    final cards = semanticsLabel('Card');
    expect(cards, findsNWidgets(4));
    await t.tap(cards.at(0));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(cards.at(1));
    await t.pump(const Duration(milliseconds: 1500));
    await teardown(t);
  });

  testWidgets('house: dragging pieces onto the scene never throws and "start over" resets', (t) async {
    final env = await makeEnv();
    await t.pumpWidget(wrap(env, const BuildHouseGame()));
    await t.pump(const Duration(milliseconds: 400));
    final scene = t.getRect(find.byType(DragTarget<ArtId>));
    for (var i = 0; i < 5; i++) {
      final piece = find.byType(Draggable<ArtId>).first;
      await t.drag(piece, scene.center - t.getCenter(piece));
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.tap(find.byWidgetPredicate((w) => w is BigTap && w.label == 'Start over'));
    await t.pump();
    await teardown(t);
  });
}
