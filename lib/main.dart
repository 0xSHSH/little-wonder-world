import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'audio/audio_service.dart';
import 'core/app_services.dart';
import 'game/session.dart';
import 'settings/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Deliberate v1 decision: portrait only (see docs/ARCHITECTURE.md).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  final settings = SettingsController(await SharedPreferences.getInstance());
  runApp(App(services: AppServices(settings: settings, audio: AudioService(settings), session: SessionController(settings))));
}
