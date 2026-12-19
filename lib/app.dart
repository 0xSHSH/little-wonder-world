import 'package:flutter/material.dart';
import 'core/app_services.dart';
import 'localization/strings.dart';
import 'ui/home_screen.dart';
import 'ui/session_end_screen.dart';

class App extends StatefulWidget {
  const App({super.key, required this.services});
  final AppServices services;
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _nav = GlobalKey<NavigatorState>();
  bool _wasEnded = false;

  @override
  void initState() {
    super.initState();
    widget.services.session.addListener(_onSession);
  }

  /// When the parent-set session ends (or a parent restarts it) replace the whole route stack, so
  /// the calm screen shows even if a game is open and nothing stale lingers underneath.
  void _onSession() {
    final ended = widget.services.session.ended;
    if (ended == _wasEnded) return;
    _wasEnded = ended;
    if (ended) widget.services.audio.stopMusic();
    _nav.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => ended ? const SessionEndScreen() : const HomeScreen()),
      (r) => false,
    );
  }

  @override
  void dispose() {
    widget.services.session.removeListener(_onSession);
    super.dispose();
  }

  /// High contrast: boosts contrast of everything drawn (art, backgrounds, UI).
  static const _contrast = ColorFilter.matrix(<double>[
    1.4, 0, 0, 0, -50, 0, 1.4, 0, 0, -50, 0, 0, 1.4, 0, -50, 0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) => AppScope(
        services: widget.services,
        child: ListenableBuilder(
          listenable: widget.services.settings,
          builder: (context, _) {
            final cfg = widget.services.settings.settings;
            return MaterialApp(
              navigatorKey: _nav,
              debugShowCheckedModeBanner: false,
              title: Strings.t(cfg.locale, 'appTitle'),
              theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFFFF9F43)),
              builder: (context, child) => cfg.highContrast ? ColorFiltered(colorFilter: _contrast, child: child) : child!,
              home: const HomeScreen(),
            );
          },
        ),
      );
}
