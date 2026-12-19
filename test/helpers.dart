import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:little_wonder_world/audio/audio_backend.dart';
import 'package:little_wonder_world/audio/audio_service.dart';
import 'package:little_wonder_world/core/app_services.dart';
import 'package:little_wonder_world/game/session.dart';
import 'package:little_wonder_world/settings/settings.dart';

class Played {
  Played(this.bytes, this.volume, this.mime);
  final Uint8List bytes;
  final double volume;
  final String? mime;
}

class FakeBackend implements AudioBackend {
  final List<Played> plays = [];
  final List<double> musicVolumes = [];
  int stops = 0, pauses = 0, resumes = 0;
  @override
  Future<void> playBytes(Uint8List bytes, double volume, {String? mime}) async => plays.add(Played(bytes, volume, mime));
  @override
  Future<void> playMusic(Uint8List bytes, double volume, {String? mime}) async => musicVolumes.add(volume);
  @override
  Future<void> setMusicVolume(double volume) async => musicVolumes.add(volume);
  @override
  Future<void> pauseMusic() async => pauses++;
  @override
  Future<void> resumeMusic() async => resumes++;
  @override
  Future<void> stopMusic() async => stops++;
}

class Env {
  Env(this.sv, this.backend, this.loads);
  final AppServices sv;
  final FakeBackend backend;
  final List<String> loads;
  SettingsController get settings => sv.settings;
}

/// Builds services with a fake audio backend and an asset loader that "has no files" by default.
Future<Env> makeEnv({Map<String, Object> prefs = const {}, Map<String, List<int>> assets = const {}, FakeBackend? backend}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(prefs);
  final settings = SettingsController(await SharedPreferences.getInstance());
  backend ??= FakeBackend();
  final loads = <String>[];
  Future<ByteData> loader(String path) async {
    loads.add(path);
    final a = assets[path];
    if (a == null) throw FlutterError('missing asset $path');
    return ByteData.sublistView(Uint8List.fromList(a));
  }

  final audio = AudioService(settings, backend: backend, loader: loader);
  final session = SessionController(settings, autoTick: false);
  return Env(AppServices(settings: settings, audio: audio, session: session), backend, loads);
}

Widget wrap(Env env, Widget child) => AppScope(services: env.sv, child: MaterialApp(home: child));

/// Disposes the tree so timers and tickers are cleaned up before the framework's end-of-test checks.
Future<void> teardown(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
}
