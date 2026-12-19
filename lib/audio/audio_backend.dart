import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

/// The only file that touches the audio plugin. Everything else uses this interface, so the game
/// logic and AudioService are fully testable with a fake.
abstract class AudioBackend {
  Future<void> playBytes(Uint8List bytes, double volume, {String? mime});
  Future<void> playMusic(Uint8List bytes, double volume, {String? mime});
  Future<void> setMusicVolume(double volume);
  Future<void> pauseMusic();
  Future<void> resumeMusic();
  Future<void> stopMusic();
}

abstract interface class NarrationBackend {
 Future<void> narrate(Uint8List bytes, double volume);
 Future<void> stopNarration();
}

class DeviceAudioBackend implements AudioBackend, NarrationBackend {
  final _speaker = AudioPlayer();
  int _generation = 0;

  @override
  Future<void> narrate(Uint8List bytes, double volume) async {
    final generation = ++_generation;
    await _speaker.stop();
    if (generation == _generation) {
      await _speaker.play(BytesSource(bytes, mimeType: 'audio/mpeg'), volume: volume);
    }
  }

  @override
  Future<void> stopNarration() {
    _generation++;
    return _speaker.stop();
  }

  static const _pool = 6;
  final List<AudioPlayer> _players = List.generate(_pool, (_) => AudioPlayer());
  final AudioPlayer _music = AudioPlayer();
  int _next = 0;

  @override
  Future<void> playBytes(Uint8List bytes, double volume, {String? mime}) async {
    final p = _players[_next++ % _pool];
    await p.stop();
    await p.play(BytesSource(bytes, mimeType: mime), volume: volume);
  }

  @override
  Future<void> playMusic(Uint8List bytes, double volume, {String? mime}) async {
    await _music.setReleaseMode(ReleaseMode.loop);
    await _music.play(BytesSource(bytes, mimeType: mime), volume: volume);
  }

  @override
  Future<void> setMusicVolume(double volume) => _music.setVolume(volume);
  @override
  Future<void> pauseMusic() => _music.pause();
  @override
  Future<void> resumeMusic() => _music.resume();
  @override
  Future<void> stopMusic() => _music.stop();
}
