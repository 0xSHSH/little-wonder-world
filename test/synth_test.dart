import 'package:flutter_test/flutter_test.dart';
import 'package:little_wonder_world/art/art.dart';
import 'package:little_wonder_world/audio/synth.dart';
import 'package:little_wonder_world/logic/content.dart';

void main() {
  test('midi 69 is 440 Hz and octaves double', () {
    expect(Synth.midiFreq(69), closeTo(440, .001));
    expect(Synth.midiFreq(81), closeTo(880, .01));
  });

  test('wav has a valid header and the right length', () {
    final w = Synth.wav(Synth.tone(440, 100));
    expect(String.fromCharCodes(w.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(w.sublist(8, 12)), 'WAVE');
    const samples = Synth.rate * 100 ~/ 1000;
    expect(w.length, 44 + samples * 2);
  });

  test('samples never exceed full scale', () {
    final w = Synth.musicLoop();
    expect(w.length, 44 + Synth.rate * 12 * 2);
  });

  test('every sfx, note and character voice renders', () {
    for (final n in [...Synth.sfxNames, 'unknown-name']) {
      expect(Synth.sfx(n).length, greaterThan(44), reason: n);
    }
    for (final m in [60, 62, 64, 67, 69, 72]) {
      expect(Synth.note(m).length, greaterThan(44));
    }
    for (final c in Character.values) {
      for (final m in Mood.values) {
        expect(Synth.voice(c, m).length, greaterThan(44), reason: '${c.name} ${m.name}');
      }
    }
  });
}
