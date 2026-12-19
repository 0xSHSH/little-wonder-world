/// Gentle automatic difficulty: two clean rounds in a row go up one level, two struggling rounds
/// go down. Never punishes; a parent can pin a fixed level (settings.difficulty 1..3 -> level 0..2).
class AdaptiveLevel {
  AdaptiveLevel({int start = 0, this.maxLevel = 2, int? fixed})
      : _level = (fixed ?? start).clamp(0, maxLevel).toInt(),
        isFixed = fixed != null;

  factory AdaptiveLevel.fromSetting(int difficulty) =>
      difficulty == 0 ? AdaptiveLevel() : AdaptiveLevel(fixed: difficulty - 1);

  final int maxLevel;
  final bool isFixed;
  int _level;
  int _good = 0, _bad = 0;
  int get level => _level;

  void record({required bool easy}) {
    if (isFixed) return;
    if (easy) {
      _bad = 0;
      if (++_good >= 2 && _level < maxLevel) {
        _level++;
        _good = 0;
      }
    } else {
      _good = 0;
      if (++_bad >= 2 && _level > 0) {
        _level--;
        _bad = 0;
      }
    }
  }
}

/// Tracks a short session of rounds inside one mini-game.
class RoundsRunner {
  RoundsRunner({required this.total, required this.adaptive});
  final int total;
  final AdaptiveLevel adaptive;
  int completed = 0;
  int mistakes = 0;

  bool get done => completed >= total;
  int get level => adaptive.level;

  /// After two mistakes the game points at the answer (gentle hint, never a failure).
  bool get needsHint => mistakes >= 2;

  void mistake() => mistakes++;

  void solved() {
    adaptive.record(easy: mistakes == 0);
    completed++;
    mistakes = 0;
  }

  void restart() {
    completed = 0;
    mistakes = 0;
  }
}
