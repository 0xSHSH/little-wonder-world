import 'dart:async';
import 'package:flutter/widgets.dart';
import '../settings/settings.dart';

/// Parent-controlled session timer. Pauses in background. Ends calmly, never with pressure.
class SessionController extends ChangeNotifier with WidgetsBindingObserver {
  SessionController(this._settings, {bool autoTick = true}) {
    WidgetsBinding.instance.addObserver(this);
    if (autoTick) _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }
  final SettingsController _settings;
  Timer? _timer;
  int elapsed = 0;
  bool ended = false;
  bool _foreground = true;

  void tick() {
    if (!_foreground || ended) return;
    elapsed++;
    _settings.addSecond();
    final limit = _settings.settings.sessionMinutes;
    if (limit > 0 && elapsed >= limit * 60) {
      ended = true;
      _settings.flush();
      notifyListeners();
    }
  }

  void restart() {
    elapsed = 0;
    ended = false;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) _settings.flush();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
