import 'dart:math';
import 'dart:ui' show Offset;
import '../art/art.dart';
import 'content.dart';

List<T> _pick<T>(Random r, List<T> src, int n) => ([...src]..shuffle(r)).take(n).toList();
int optionCount(int level) => (2 + level).clamp(2, 4).toInt();

class FindRound {
  FindRound(this.options, this.target);
  final List<AnimalInfo> options;
  final AnimalInfo target;
}

FindRound makeFindRound(Random r, int level, {String? avoid}) {
  final opts = _pick(r, animals, optionCount(level));
  var cands = opts.where((a) => a.id != avoid).toList();
  if (cands.isEmpty) cands = opts;
  return FindRound(opts, cands[r.nextInt(cands.length)]);
}

class ColorRound {
  ColorRound(this.baskets, this.item);
  final List<ColorInfo> baskets;
  final ColorItem item;
  ColorInfo get answer => baskets.firstWhere((b) => b.id == item.colorId);
}

ColorRound makeColorRound(Random r, int level, {String? avoid}) {
  final b = _pick(r, colorInfos, optionCount(level));
  var items = colorItems.where((i) => b.any((c) => c.id == i.colorId) && i.id != avoid).toList();
  if (items.isEmpty) items = colorItems.where((i) => b.any((c) => c.id == i.colorId)).toList();
  return ColorRound(b, items[r.nextInt(items.length)]);
}

class CountRound {
  CountRound(this.stars);
  final List<Offset> stars; // normalised 0..1 positions
  int get n => stars.length;
}

CountRound makeCountRound(Random r, int level) {
  final lo = 1 + level, hi = 3 + level * 2;
  final n = lo + r.nextInt(hi - lo + 1);
  final cells = _pick(r, List<int>.generate(9, (i) => i), n);
  double j() => (r.nextDouble() - .5) * .1;
  return CountRound([for (final c in cells) Offset((c % 3 + .5) / 3 + j(), (c ~/ 3 + .5) / 3 + j())]);
}

class ShapeRound {
  ShapeRound(this.slots, this.tray);
  final List<ShapeInfo> slots; // outlines, left to right
  final List<ShapeInfo> tray; // draggable pieces (different order)
}

ShapeRound makeShapeRound(Random r, int level) {
  final s = _pick(r, shapeInfos, optionCount(level));
  var tray = [...s]..shuffle(r);
  if (s.length > 1 && _same(s, tray)) tray = [...s.skip(1), s.first];
  return ShapeRound(s, tray);
}

bool _same<T>(List<T> a, List<T> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class FeedRound {
  FeedRound(this.animal, this.options);
  final AnimalInfo animal;
  final List<FoodInfo> options;
  FoodInfo get answer => foodById(animal.likes!);
}

FeedRound makeFeedRound(Random r, int level, {String? avoid}) {
  final hungry = animals.where((a) => a.likes != null).toList();
  var cands = hungry.where((a) => a.id != avoid).toList();
  if (cands.isEmpty) cands = hungry;
  final a = cands[r.nextInt(cands.length)];
  final wrong = _pick(r, foods.where((f) => f.id != a.likes).toList(), optionCount(level) - 1);
  return FeedRound(a, ([foodById(a.likes!), ...wrong]..shuffle(r)));
}

enum CardState { down, up, matched }

enum FlipResult { ignored, first, matched, mismatch }

/// Memory game with no timers inside the logic. A mismatch stays face-up until the UI calls
/// [resolve] (after a short pause) or the child taps another card, so nothing is ever rushed.
class MemoryBoard {
  MemoryBoard(List<String> ids, Random r)
      : cards = ([...ids, ...ids]..shuffle(r)),
        state = List.filled(ids.length * 2, CardState.down);
  final List<String> cards;
  final List<CardState> state;
  int? _first, _second;

  bool get awaitingResolve => _second != null;
  bool get complete => state.every((s) => s == CardState.matched);

  FlipResult flip(int i) {
    if (i < 0 || i >= cards.length || state[i] != CardState.down) return FlipResult.ignored;
    if (awaitingResolve) resolve();
    state[i] = CardState.up;
    if (_first == null) {
      _first = i;
      return FlipResult.first;
    }
    final f = _first!;
    if (cards[f] == cards[i]) {
      state[f] = state[i] = CardState.matched;
      _first = null;
      return FlipResult.matched;
    }
    _second = i;
    return FlipResult.mismatch;
  }

  void resolve() {
    if (_second == null) return;
    state[_first!] = CardState.down;
    state[_second!] = CardState.down;
    _first = _second = null;
  }
}

int memoryPairs(int level) => 2 + level;

class HouseSlot {
  const HouseSlot(this.art, this.center, this.size);
  final ArtId art;
  final Offset center; // normalised
  final double size; // fraction of scene width
}

const houseSlots = <HouseSlot>[
  HouseSlot(ArtId.roof, Offset(.5, .36), .62),
  HouseSlot(ArtId.door, Offset(.5, .72), .2),
  HouseSlot(ArtId.window, Offset(.27, .62), .17),
  HouseSlot(ArtId.window, Offset(.73, .62), .17),
];

const houseDecor = <ArtId>[ArtId.tree, ArtId.flower];

class HouseBuild {
  static const snap = .24;
  static const maxExtras = 10;
  final List<bool> filled = List.filled(houseSlots.length, false);
  final List<(ArtId, Offset)> extras = [];

  bool get complete => filled.every((f) => f);

  bool canUse(ArtId art) =>
      houseDecor.contains(art) || [for (var i = 0; i < houseSlots.length; i++) if (!filled[i] && houseSlots[i].art == art) i].isNotEmpty;

  /// Returns true if the piece was accepted (snapped into a slot or placed as decoration).
  bool place(ArtId art, Offset norm) {
    if (houseDecor.contains(art)) {
      if (extras.length >= maxExtras) extras.removeAt(0);
      extras.add((art, Offset(norm.dx.clamp(0.0, 1.0).toDouble(), norm.dy.clamp(0.0, 1.0).toDouble())));
      return true;
    }
    int? best;
    var bestD = double.infinity;
    for (var i = 0; i < houseSlots.length; i++) {
      if (filled[i] || houseSlots[i].art != art) continue;
      final d = (houseSlots[i].center - norm).distance;
      if (d < snap && d < bestD) {
        best = i;
        bestD = d;
      }
    }
    if (best == null) return false;
    filled[best] = true;
    return true;
  }

  void reset() {
    filled.fillRange(0, filled.length, false);
    extras.clear();
  }
}

class NoteRecorder {
  static const cap = 12;
  final List<int> notes = [];
  void add(int n) {
    if (notes.length >= cap) notes.removeAt(0);
    notes.add(n);
  }

  void clear() => notes.clear();
}

/// Flower growth stages for the meadow chain: sprout -> bud -> bloom, with a short cooldown so a
/// cloud sweeping across grows one stage at a time.
class FlowerGrowth {
  static const cooldown = 1.0;
  int stage = 0;
  double _last = -100;
  ArtId get art => const [ArtId.sprout, ArtId.bud, ArtId.flower][stage];
  bool get bloomed => stage >= 2;

  bool tryGrow(double now) {
    if (bloomed || now - _last < cooldown) return false;
    _last = now;
    stage++;
    return true;
  }
}
