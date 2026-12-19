import 'package:flutter/material.dart';
import '../art/art.dart';
import '../art/characters.dart';
import '../core/app_services.dart';
import '../localization/strings.dart';
import '../logic/content.dart';
import 'home_screen.dart';

/// Calm end-of-session screen: sleepy Bobo, no pressure, no countdown, no "come back" language.
class SessionEndScreen extends StatelessWidget {
  const SessionEndScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final sv = AppScope.of(context);
    final loc = sv.settings.settings.locale;
    return Scaffold(
      backgroundColor: const Color(0xFF27406B),
      body: SafeArea(
        child: Stack(children: [
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const ArtWidget(ArtId.moon, size: 110),
              CharacterWidget(Character.bobo, size: 140, reducedMotion: sv.settings.settings.reducedMotion),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(Strings.t(loc, 'sessionDone'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, color: Colors.white)),
              ),
            ]),
          ),
          const Positioned(right: 8, bottom: 8, child: AdultEntry(light: true)),
        ]),
      ),
    );
  }
}
