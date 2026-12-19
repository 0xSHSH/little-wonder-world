import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../art/art.dart' show Mood;
import '../localization/strings.dart';
import '../logic/content.dart' show Character;
import '../settings/settings.dart';
import 'audio_backend.dart';
import 'sound_bank.dart';
import 'synth.dart';
import 'voice_lines.dart';

/// Offline-first audio. For every sound it first looks for a bundled file under assets/audio/**;
/// if absent it falls back to a generated sound (or, for voice, a soft prompt blip plus caption).
/// It never throws into gameplay. Volumes: master x channel (sfx / voice / music).
class AudioService with WidgetsBindingObserver {
  AudioService(this._settings, {AudioBackend? backend, AssetLoader? loader})
      : _backend = backend ?? DeviceAudioBackend(),
        _bank = SoundBank(loader ?? rootBundle.load) {
    _settings.addListener(_onSettings);
    WidgetsBinding.instance.addObserver(this);
  }
  final SettingsController _settings;
  final AudioBackend _backend;
  final SoundBank _bank;
  final Map<String, Uint8List> _synth = {};
  final ValueNotifier<String?> caption = ValueNotifier(null);
  bool _musicOn = false;
  bool get musicPlaying => _musicOn;

  AppSettings get _s => _settings.settings;
  double _vol(double channel) => (_s.master * channel).clamp(0.0, 1.0).toDouble();

  Future<void> _play(String assetPath, Uint8List Function()? fallback, double channel) async {
    final v = _vol(channel);
    if (v <= 0) return;
    try {
      final a = await _bank.asset(assetPath);
      if (a != null) {
        await _backend.playBytes(a, v);
      } else if (fallback != null) {
        await _backend.playBytes(_synth.putIfAbsent(assetPath, fallback), v, mime: 'audio/wav');
      }
    } catch (_) {/* audio interrupted or unavailable: gameplay continues silently */}
  }

  Future<void> sfx(String name) => _play('assets/audio/sfx/$name.mp3', () => Synth.sfx(name), _s.sfx);

  Future<void> note(int midi) => _play('assets/audio/notes/$midi.mp3', () => Synth.note(midi), _s.sfx);

  Future<void> character(Character c, Mood m) =>
      _play('assets/audio/char/${c.name}_${m.name}.mp3', () => Synth.voice(c, m), _s.voice);

  /// Speaks [line]: sets the caption (always), plays the recording if installed, otherwise a prompt blip.
  int _voiceRequest = 0;
  Future<void> say(VoiceLine line) async {
    final loc = _s.locale;
    caption.value = Strings.t(loc, line.textKey, args: {for (final e in line.args.entries) e.key: Strings.t(loc, e.value)});
    final request = ++_voiceRequest;
    final path = 'assets/audio/voice/$loc/${line.key}.mp3';
    final backend = _backend;
    if (backend is NarrationBackend && _vol(_s.voice) > 0) {
      final bytes = await _bank.asset(path);
      if (request != _voiceRequest || _vol(_s.voice) <= 0) return;
      if (bytes != null) {
        try {
          await (backend as NarrationBackend).narrate(bytes, _vol(_s.voice));
        } catch (_) {
          // Captions remain available if playback fails.
        }
        return;
      }
    }
    await _play(path, () => Synth.sfx('prompt'), _s.voice);
  }

  void _stopVoice() {
    _voiceRequest++;
    if (_backend is NarrationBackend) {
      (_backend as NarrationBackend).stopNarration().catchError((_) {});
    }
  }

  void clearCaption() {
    _stopVoice();
    caption.value = null;
  }

  Future<void> startMusic() async {
    if (_musicOn || _vol(_s.music) <= 0) return;
    _musicOn = true;
    try {
      final a = await _bank.asset('assets/audio/music/theme.mp3');
      await _backend.playMusic(a ?? _synth.putIfAbsent('music', Synth.musicLoop), _vol(_s.music), mime: a == null ? 'audio/wav' : null);
    } catch (_) {
      _musicOn = false;
    }
  }

  Future<void> stopMusic() async {
    if (!_musicOn) return;
    _musicOn = false;
    try {
      await _backend.stopMusic();
    } catch (_) {}
  }

  void _onSettings() {
    if (_vol(_s.voice) <= 0) _stopVoice();
    if (!_musicOn) return;
    final v = _vol(_s.music);
    if (v <= 0) {
      stopMusic();
    } else {
      _backend.setMusicVolume(v).catchError((_) {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _stopVoice();
    if (!_musicOn) return;
    if (state == AppLifecycleState.resumed) {
      _backend.resumeMusic().catchError((_) {});
    } else {
      _backend.pauseMusic().catchError((_) {});
    }
  }

  void dispose() {
    _stopVoice();
    _settings.removeListener(_onSettings);
    WidgetsBinding.instance.removeObserver(this);
  }
}
