import '../logic/content.dart';

/// One spoken instruction. [key] is the audio file name (assets/audio/voice/<locale>/<key>.mp3);
/// [textKey] + [args] build the on-screen caption from localized strings.
class VoiceLine {
  const VoiceLine(this.key, this.textKey, [this.args = const {}]);
  final String key, textKey;
  final Map<String, String> args; // placeholder -> string key
}

class VoiceLines {
  static VoiceLine find(AnimalInfo a) => VoiceLine('find_${a.id}', 'findPrompt', {'a': a.nameKey});
  static VoiceLine yesAnimal(AnimalInfo a) => VoiceLine('yes_${a.id}', 'yesAnimal', {'a': a.nameKey});
  static VoiceLine color(ColorItem i) => VoiceLine('color_${i.id}', 'colorPrompt', {'item': i.nameKey, 'color': 'color_${i.colorId}'});
  static VoiceLine colorYes(ColorItem i) => VoiceLine('coloryes_${i.id}', 'colorYes', {'item': i.nameKey, 'color': 'color_${i.colorId}'});
  static VoiceLine shape(ShapeInfo s) => VoiceLine('shape_${s.id}', 'shapePrompt', {'shape': s.nameKey});
  static VoiceLine shapeYes(ShapeInfo s) => VoiceLine('shapeyes_${s.id}', 'shapeYes', {'shape': s.nameKey});
  static VoiceLine number(int n) => VoiceLine('num_$n', 'num_$n');
  static VoiceLine countDone(int n) => VoiceLine('countdone_$n', 'countDone', {'n': 'num_$n'});
  static VoiceLine feed(AnimalInfo a) => VoiceLine('feed_${a.id}', 'feedPrompt', {'animal': a.nameKey});
  static VoiceLine feedYes(AnimalInfo a, FoodInfo f) =>
      VoiceLine('feedyes_${a.id}_${f.id}', 'feedYes', {'animal': a.nameKey, 'food': f.nameKey});
  static const feedNo = VoiceLine('feed_no', 'feedNo');
  static const great = VoiceLine('great', 'great');
  static const wow = VoiceLine('wow', 'wow');
  static const tryAnother = VoiceLine('try_another', 'tryAnother');
  static const memory = VoiceLine('memory', 'memoryPrompt');
  static const memoryMatch = VoiceLine('memory_match', 'memoryMatch');
  static const build = VoiceLine('build', 'buildPrompt');
  static const buildDone = VoiceLine('build_done', 'buildDone');
  static const music = VoiceLine('music', 'musicPrompt');
  static const sessionDone = VoiceLine('session_done', 'sessionDone');

  /// Every line the game can speak: drives the recording checklist and the completeness tests.
  static List<VoiceLine> all() => [
        for (final a in animals) ...[find(a), yesAnimal(a)],
        for (final i in colorItems) ...[color(i), colorYes(i)],
        for (final s in shapeInfos) ...[shape(s), shapeYes(s)],
        for (var n = 1; n <= 10; n++) ...[number(n), countDone(n)],
        for (final a in animals.where((a) => a.likes != null)) ...[feed(a), feedYes(a, foodById(a.likes!))],
        feedNo, great, wow, tryAnother, memory, memoryMatch, build, buildDone, music, sessionDone,
      ];
}
