import 'package:flutter/widgets.dart';
import '../audio/audio_service.dart';
import '../game/session.dart';
import '../settings/settings.dart';

/// Plain-object service holder passed down the tree (no DI package needed).
class AppServices {
  AppServices({required this.settings, required this.audio, required this.session});
  final SettingsController settings;
  final AudioService audio;
  final SessionController session;
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});
  final AppServices services;
  static AppServices of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<AppScope>()!.services;
  @override
  bool updateShouldNotify(AppScope old) => services != old.services;
}
