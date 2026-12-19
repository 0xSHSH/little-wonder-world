import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_wonder_world/art/art.dart';
import 'package:little_wonder_world/logic/adaptive.dart';
import 'package:little_wonder_world/logic/content.dart';
import 'package:little_wonder_world/logic/rounds.dart';

void main() {
  group('AdaptiveLevel / RoundsRunner', () {
    test('two clean rounds level up, capped at max', () {
      final a = AdaptiveLevel();
      a.record(easy: true);
      expect(a.level, 0);
      a.record(easy: true);
      expect(a.level, 1);
      for (var i = 0; i < 10; i++) {
        a.record(easy: true);
      }
      expect(a.level, 2);
    });

    test('two struggling rounds level down but never below 0; a clean round resets the streak', () {
      final a = AdaptiveLevel(start: 2);
      a.record(easy: false);
      a.record(easy: true);
      a.record(easy: false);
      expect(a.level, 2);
      a.record(easy: false);
      expect(a.level, 1);
      for (var i = 0; i < 10; i++) {
        a.record(easy: false);
      }
      expect(a.level, 0);
    });

    test('parent-fixed difficulty never changes', () {
      final a = AdaptiveLevel.fromSetting(3);
      expect(a.level, 2);
      expect(a.isFixed, isTrue);
      a.record(easy: false);
      a.record(easy: false);
      expect(a.level, 2);
      expect(AdaptiveLevel.fromSetting(0).isFixed, isFalse);
      expect(AdaptiveLevel.fromSetting(1).level, 0);
    });

    test('runner hints after two mistakes, resets per round, finishes and restarts', () {
      final r = RoundsRunner(total: 2, adaptive: AdaptiveLevel());
      r.mistake();
      expect(r.needsHint, isFalse);
      r.mistake();
      expect(r.needsHint, isTrue);
      r.solved();
      expect(r.mistakes, 0);
      expect(r.done, isFalse);
      r.solved();
      expect(r.done, isTrue);
      r.restart();
      expect(r.completed, 0);
    });
  });

  group('round generators', () {
    for (var level = 0; level <= 2; level++) {
      test('find round level $level', () {
        final r = Random(level);
        for (var i = 0; i < 200; i++) {
          final avoid = animals[r.nextInt(animals.length)].id;
          final f = makeFindRound(r, level, avoid: avoid);
          expect(f.options.length, optionCount(level));
          expect({for (final o in f.options) o.id}.length, f.options.length);
          expect(f.options, contains(f.target));
          if (f.options.any((o) => o.id == avoid) && f.options.length > 1) expect(f.target.id, isNot(avoid));
        }
      });

      test('color round level $level', () {
        final r = Random(level);
        for (var i = 0; i < 200; i++) {
          final c = makeColorRound(r, level);
          expect(c.baskets.length, optionCount(level));
          expect({for (final b in c.baskets) b.id}.length, c.baskets.length);
          expect(c.baskets.map((b) => b.id), contains(c.item.colorId));
          expect(c.answer.id, c.item.colorId);
        }
      });

      test('count round level $level', () {
        final r = Random(level);
        for (var i = 0; i < 200; i++) {
          final c = makeCountRound(r, level);
          expect(c.n, inInclusiveRange(1 + level, 3 + level * 2));
          for (final p in c.stars) {
            expect(p.dx, inInclusiveRange(0, 1));
            expect(p.dy, inInclusiveRange(0, 1));
          }
          for (var a = 0; a < c.n; a++) {
            for (var b = a + 1; b < c.n; b++) {
              expect((c.stars[a] - c.stars[b]).distance, greaterThan(.2));
            }
          }
        }
      });

      test('shape round level $level', () {
        final r = Random(level);
        for (var i = 0; i < 200; i++) {
          final s = makeShapeRound(r, level);
          expect(s.slots.length, optionCount(level));
          expect({for (final x in s.slots) x.id}, {for (final x in s.tray) x.id});
          if (s.slots.length > 1) expect([for (final x in s.slots) x.id], isNot([for (final x in s.tray) x.id]));
        }
      });

      test('feed round level $level', () {
        final r = Random(level);
        for (var i = 0; i < 200; i++) {
          final f = makeFeedRound(r, level);
          expect(f.options.length, optionCount(level));
          expect({for (final o in f.options) o.id}.length, f.options.length);
          expect(f.options.map((o) => o.id), contains(f.animal.likes));
          expect(likesFood(f.animal.id, f.answer.id), isTrue);
          expect(f.options.where((o) => likesFood(f.animal.id, o.id)).length, 1);
        }
      });
    }

    test('content is consistent', () {
      expect(animals.where((a) => a.likes != null).length, greaterThanOrEqualTo(4));
      for (final a in animals.where((a) => a.likes != null)) {
        expect(foods.map((f) => f.id), contains(a.likes));
      }
      expect(likesFood('cat', 'bone'), isFalse);
      expect(likesFood('rabbit', 'carrot'), isTrue);
      for (final i in colorItems) {
        expect(colorInfos.map((c) => c.id), contains(i.colorId));
      }
    });
  });

  group('MemoryBoard', () {
    MemoryBoard board() => MemoryBoard(['cat', 'dog'], Random(3));
    List<int> idx(MemoryBoard b, String id) => [for (var i = 0; i < b.cards.length; i++) if (b.cards[i] == id) i];

    test('match keeps both cards up and flips are ignored afterwards', () {
      final b = board();
      final p = idx(b, 'cat');
      expect(b.flip(p[0]), FlipResult.first);
      expect(b.flip(p[1]), FlipResult.matched);
      expect(b.state[p[0]], CardState.matched);
      expect(b.flip(p[0]), FlipResult.ignored);
      expect(b.flip(99), FlipResult.ignored);
      expect(b.flip(-1), FlipResult.ignored);
      expect(b.complete, isFalse);
    });

    test('mismatch waits for resolve; tapping another card resolves it first', () {
      final b = board();
      final c = idx(b, 'cat'), d = idx(b, 'dog');
      expect(b.flip(c[0]), FlipResult.first);
      expect(b.flip(d[0]), FlipResult.mismatch);
      expect(b.awaitingResolve, isTrue);
      expect(b.flip(c[0]), FlipResult.ignored); // still face-up: ignored, not counted
      expect(b.flip(d[1]), FlipResult.first); // resolves the mismatch, then flips
      expect(b.state[c[0]], CardState.down);
      expect(b.state[d[0]], CardState.down);
      expect(b.awaitingResolve, isFalse);
    });

    test('completing every pair is detected', () {
      final b = board();
      for (final id in ['cat', 'dog']) {
        final p = idx(b, id);
        b.flip(p[0]);
        b.flip(p[1]);
      }
      expect(b.complete, isTrue);
    });

    test('pairs grow with level', () {
      expect([memoryPairs(0), memoryPairs(1), memoryPairs(2)], [2, 3, 4]);
    });
  });

  group('HouseBuild', () {
    test('pieces snap near their slot and not far from it', () {
      final h = HouseBuild();
      expect(h.place(ArtId.roof, const Offset(.9, .9)), isFalse);
      expect(h.place(ArtId.roof, const Offset(.5, .4)), isTrue);
      expect(h.place(ArtId.roof, const Offset(.5, .4)), isFalse); // already filled
      expect(h.canUse(ArtId.roof), isFalse);
    });

    test('two windows go to two different slots, and the house completes', () {
      final h = HouseBuild();
      expect(h.place(ArtId.window, const Offset(.3, .6)), isTrue);
      expect(h.place(ArtId.window, const Offset(.3, .6)), isFalse); // left slot taken, right slot too far
      expect(h.place(ArtId.window, const Offset(.7, .6)), isTrue);
      expect(h.place(ArtId.door, const Offset(.5, .7)), isTrue);
      expect(h.complete, isFalse);
      expect(h.place(ArtId.roof, const Offset(.5, .36)), isTrue);
      expect(h.complete, isTrue);
    });

    test('decorations go anywhere, are clamped, capped, and reset clears everything', () {
      final h = HouseBuild();
      for (var i = 0; i < HouseBuild.maxExtras + 3; i++) {
        expect(h.place(ArtId.tree, const Offset(2.0, -1.0)), isTrue);
      }
      expect(h.extras.length, HouseBuild.maxExtras);
      expect(h.extras.first.$2, const Offset(1, 0));
      h.place(ArtId.door, const Offset(.5, .72));
      h.reset();
      expect(h.extras, isEmpty);
      expect(h.filled.every((f) => !f), isTrue);
    });
  });

  test('NoteRecorder keeps only the last notes', () {
    final r = NoteRecorder();
    for (var i = 0; i < NoteRecorder.cap + 5; i++) {
      r.add(i % 5);
    }
    expect(r.notes.length, NoteRecorder.cap);
    r.clear();
    expect(r.notes, isEmpty);
  });

  test('FlowerGrowth advances one stage at a time with a cooldown', () {
    final f = FlowerGrowth();
    expect(f.art, ArtId.sprout);
    expect(f.tryGrow(0), isTrue);
    expect(f.art, ArtId.bud);
    expect(f.tryGrow(.5), isFalse);
    expect(f.tryGrow(1.2), isTrue);
    expect(f.bloomed, isTrue);
    expect(f.art, ArtId.flower);
    expect(f.tryGrow(10), isFalse);
  });
}
