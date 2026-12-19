import 'package:flutter_test/flutter_test.dart';
import 'package:little_wonder_world/audio/voice_lines.dart';
import 'package:little_wonder_world/localization/strings.dart';
import 'package:little_wonder_world/localization/strings_en.dart';
import 'package:little_wonder_world/logic/content.dart';
import 'package:little_wonder_world/worlds/world_def.dart';

void main() {
  test('every registered locale has every English key', () {
    for (final l in Strings.supported) {
      expect(Strings.missingKeys(l), isEmpty, reason: l);
    }
  });

  test('unknown locale and unknown key fall back safely', () {
    expect(Strings.t('xx', 'great'), 'Great exploring!');
    expect(Strings.t('en', 'no_such_key'), 'no_such_key');
  });

  test('placeholders are replaced', () {
    expect(Strings.t('en', 'findPrompt', args: {'a': 'dog'}), 'Can you find the dog?');
  });

  test('every voice line resolves to complete text with no leftover placeholders', () {
    final keys = <String>{};
    for (final v in VoiceLines.all()) {
      expect(keys.add(v.key), isTrue, reason: 'duplicate voice key ${v.key}');
      expect(stringsEn.containsKey(v.textKey), isTrue, reason: v.textKey);
      for (final ref in v.args.values) {
        expect(stringsEn.containsKey(ref), isTrue, reason: ref);
      }
      final text = Strings.t('en', v.textKey, args: {for (final e in v.args.entries) e.key: Strings.t('en', e.value)});
      expect(text.contains('{'), isFalse, reason: text);
    }
  });

  test('content, worlds and games all have names', () {
    for (final a in animals) {
      expect(stringsEn, contains(a.nameKey));
    }
    for (final f in foods) {
      expect(stringsEn, contains(f.nameKey));
    }
    for (final c in colorInfos) {
      expect(stringsEn, contains(c.nameKey));
    }
    for (final i in colorItems) {
      expect(stringsEn, contains(i.nameKey));
    }
    for (final s in shapeInfos) {
      expect(stringsEn, contains(s.nameKey));
    }
    for (final c in Character.values) {
      expect(stringsEn, contains(c.nameKey));
    }
    for (final w in worldInfos.values) {
      expect(stringsEn, contains(w.nameKey));
    }
    for (final g in gameInfos.values) {
      expect(stringsEn, contains(g.nameKey));
      expect(stringsEn, contains('cat_${g.cat.name}'));
    }
    expect(worldInfos.length, 5);
    expect(gameInfos.length, 8);
    // every game is reachable from some world
    final reachable = {for (final w in worldInfos.values) ...w.games};
    expect(reachable, GameId.values.toSet());
  });
}
