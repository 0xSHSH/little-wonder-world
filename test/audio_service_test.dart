import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_wonder_world/art/art.dart';
import 'package:little_wonder_world/audio/voice_lines.dart';
import 'package:little_wonder_world/logic/content.dart';
import 'helpers.dart';

void main() {
  test('missing asset falls back to a generated wav', () async {
    final env = await makeEnv();
    await env.sv.audio.sfx('pop');
    expect(env.backend.plays, hasLength(1));
    expect(env.backend.plays.single.mime, 'audio/wav');
    expect(String.fromCharCodes(env.backend.plays.single.bytes.sublist(0, 4)), 'RIFF');
  });

  test('a bundled asset takes priority over the generated sound', () async {
    final env = await makeEnv(assets: {'assets/audio/sfx/pop.mp3': [1, 2, 3]});
    await env.sv.audio.sfx('pop');
    expect(env.backend.plays.single.bytes, [1, 2, 3]);
    expect(env.backend.plays.single.mime, isNull);
  });

  test('volume is master x channel and zero means silent', () async {
    final env = await makeEnv();
    env.settings.update(env.settings.settings.copyWith(master: .5, sfx: .8));
    await env.sv.audio.sfx('pop');
    expect(env.backend.plays.single.volume, closeTo(.4, 1e-9));
    env.settings.update(env.settings.settings.copyWith(master: 0));
    await env.sv.audio.sfx('pop');
    expect(env.backend.plays, hasLength(1));
  });

  test('each file is looked up once, even when missing', () async {
    final env = await makeEnv();
    for (var i = 0; i < 4; i++) {
      await env.sv.audio.sfx('chime');
    }
    expect(env.loads.where((p) => p.endsWith('chime.mp3')), hasLength(1));
    expect(env.backend.plays, hasLength(4));
  });

  test('a failing backend never throws into gameplay', () async {
    final env = await makeEnv(backend: _ThrowingBackend());
    await expectLater(env.sv.audio.note(60), completes);
    await expectLater(env.sv.audio.startMusic(), completes);
  });

  test('say sets a localized caption and plays a prompt blip when no recording exists', () async {
    final env = await makeEnv();
    await env.sv.audio.say(VoiceLines.find(animalById('cat')));
    expect(env.sv.audio.caption.value, 'Can you find the cat?');
    expect(env.backend.plays, hasLength(1));
    await env.sv.audio.say(VoiceLines.countDone(3));
    expect(env.sv.audio.caption.value, 'three! Great counting!');
  });

  test('voice volume 0 still shows the caption but plays nothing', () async {
    final env = await makeEnv();
    env.settings.update(env.settings.settings.copyWith(voice: 0));
    await env.sv.audio.say(VoiceLines.great);
    expect(env.sv.audio.caption.value, 'Great exploring!');
    expect(env.backend.plays, isEmpty);
  });

  test('character voices play per mood', () async {
    final env = await makeEnv();
    await env.sv.audio.character(Character.pip, Mood.happy);
    expect(env.backend.plays, hasLength(1));
  });

  test('music starts once, follows the slider and stops at zero', () async {
    final env = await makeEnv();
    await env.sv.audio.startMusic();
    await env.sv.audio.startMusic();
    expect(env.backend.musicVolumes, hasLength(1));
    expect(env.sv.audio.musicPlaying, isTrue);
    env.settings.update(env.settings.settings.copyWith(music: .6));
    await Future<void>.delayed(Duration.zero);
    expect(env.backend.musicVolumes.last, closeTo(.8 * .6, 1e-9));
    env.settings.update(env.settings.settings.copyWith(music: 0));
    await Future<void>.delayed(Duration.zero);
    expect(env.sv.audio.musicPlaying, isFalse);
    expect(env.backend.stops, 1);
  });
}

class _ThrowingBackend extends FakeBackend {
  @override
  Future<void> playBytes(Uint8List bytes, double volume, {String? mime}) async => throw StateError('audio focus lost');
  @override
  Future<void> playMusic(Uint8List bytes, double volume, {String? mime}) async => throw StateError('no device');
}
