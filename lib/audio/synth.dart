import 'dart:math' as math;
import 'dart:typed_data';
import '../art/art.dart' show Mood;
import '../logic/content.dart' show Character;

/// Tiny offline sound generator (16-bit mono WAV). Gives every game audio with zero audio assets;
/// real recordings dropped into assets/audio/** automatically take priority (see AudioService).
class Synth {
  static const rate = 22050;
  static const sfxNames = ['pop', 'chime', 'soft', 'boing', 'grow', 'flutter', 'splash', 'whoosh', 'prompt', 'bubble', 'twinkle'];

  static double midiFreq(int m) => 440.0 * math.pow(2.0, (m - 69) / 12.0);

  static List<double> tone(double f, int ms, {double vol = .4, bool tri = false, double? endF}) {
    final n = rate * ms ~/ 1000;
    final out = List<double>.filled(n, 0);
    var ph = 0.0;
    const att = rate * .008;
    for (var i = 0; i < n; i++) {
      final t = i / n;
      final fr = endF == null ? f : f + (endF - f) * t;
      ph += 2 * math.pi * fr / rate;
      final env = math.min(1.0, i / att) * math.pow(1 - t, 1.4);
      final s = tri ? (2 / math.pi) * math.asin(math.sin(ph)) : math.sin(ph);
      out[i] = s * vol * env;
    }
    return out;
  }

  static List<double> _cat(List<List<double>> parts) => [for (final p in parts) ...p];

  static Uint8List wav(List<double> s) {
    final d = ByteData(44 + s.length * 2);
    void str(int o, String t) {
      for (var i = 0; i < t.length; i++) {
        d.setUint8(o + i, t.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    d.setUint32(4, 36 + s.length * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    d.setUint32(16, 16, Endian.little);
    d.setUint16(20, 1, Endian.little);
    d.setUint16(22, 1, Endian.little);
    d.setUint32(24, rate, Endian.little);
    d.setUint32(28, rate * 2, Endian.little);
    d.setUint16(32, 2, Endian.little);
    d.setUint16(34, 16, Endian.little);
    str(36, 'data');
    d.setUint32(40, s.length * 2, Endian.little);
    for (var i = 0; i < s.length; i++) {
      d.setInt16(44 + i * 2, (s[i].clamp(-1.0, 1.0) * 32767).round(), Endian.little);
    }
    return d.buffer.asUint8List();
  }

  static Uint8List note(int midi, {int ms = 700}) => wav(tone(midiFreq(midi), ms, vol: .42));

  static Uint8List sfx(String name) {
    switch (name) {
      case 'chime':
        return wav(_cat([tone(523, 130, vol: .3), tone(659, 130, vol: .3), tone(784, 320, vol: .3)]));
      case 'soft':
        return wav(tone(220, 180, vol: .22, tri: true));
      case 'boing':
        return wav(tone(260, 240, vol: .3, tri: true, endF: 520));
      case 'grow':
        return wav(_cat([tone(330, 110, vol: .3), tone(440, 110, vol: .3), tone(550, 220, vol: .3)]));
      case 'flutter':
        return wav(_cat([tone(700, 70, vol: .2, tri: true), tone(820, 90, vol: .2, tri: true)]));
      case 'splash':
        return wav(tone(320, 160, vol: .25, endF: 120));
      case 'whoosh':
        return wav(tone(200, 220, vol: .2, tri: true, endF: 640));
      case 'prompt':
        return wav(_cat([tone(660, 90, vol: .22, tri: true), tone(880, 130, vol: .22, tri: true)]));
      case 'twinkle':
        return wav(_cat([tone(1046, 90, vol: .2), tone(1318, 160, vol: .2)]));
      case 'bubble':
      case 'pop':
      default:
        return wav(tone(520, 80, vol: .3, endF: 760));
    }
  }

  /// Wordless character voices: each character has its own pitch; mood changes the contour.
  static Uint8List voice(Character c, Mood m) {
    final f = const {Character.milo: 330.0, Character.luna: 523.0, Character.pip: 880.0, Character.bobo: 196.0}[c]!;
    switch (m) {
      case Mood.happy:
        return wav(_cat([tone(f, 90, vol: .3, tri: true), tone(f * 1.25, 90, vol: .3, tri: true), tone(f * 1.5, 150, vol: .3, tri: true)]));
      case Mood.surprised:
        return wav(tone(f, 170, vol: .3, tri: true, endF: f * 1.6));
      case Mood.neutral:
        return wav(tone(f, 110, vol: .25, tri: true));
    }
  }

  /// Soft 12-second pentatonic loop for background music (quiet by default).
  static Uint8List musicLoop() {
    const seq = [60, 64, 67, 69, 67, 64, 62, 64, 60, 67, 64, 62, 60, 64, 69, 67];
    const total = rate * 12;
    final buf = List<double>.filled(total, 0);
    for (var k = 0; k < seq.length; k++) {
      final start = (k * .75 * rate).round();
      final t = tone(midiFreq(seq[k]), 1400, vol: .11);
      for (var i = 0; i < t.length && start + i < total; i++) {
        buf[start + i] += t[i];
      }
    }
    return wav(buf);
  }
}
