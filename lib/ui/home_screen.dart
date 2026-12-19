import 'dart:async';
import 'package:flutter/material.dart';
import '../art/art.dart';
import '../core/app_services.dart';
import '../localization/strings.dart';
import '../parent/gate_screen.dart';
import '../parent/parent_screen.dart';
import '../worlds/world_def.dart';
import 'intro_overlay.dart';
import 'world_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final sv = AppScope.of(context);
    return ListenableBuilder(
      listenable: sv.settings,
      builder: (context, _) {
        final cfg = sv.settings.settings;
        return Scaffold(
          backgroundColor: const Color(0xFFBFE9FF),
          body: SafeArea(
            child: Stack(children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(spacing: 20, runSpacing: 20, alignment: WrapAlignment.center, children: [
                    for (final w in worldInfos.values) _WorldTile(info: w),
                  ]),
                ),
              ),
              const Positioned(right: 8, bottom: 8, child: AdultEntry()),
              if (!cfg.onboarded) Positioned.fill(child: IntroOverlay(onDone: sv.settings.markOnboarded)),
            ]),
          ),
        );
      },
    );
  }
}

class _WorldTile extends StatelessWidget {
  const _WorldTile({required this.info});
  final WorldInfo info;
  @override
  Widget build(BuildContext context) {
    final sv = AppScope.of(context);
    final cfg = sv.settings.settings;
    return Semantics(
      button: true, label: Strings.t(cfg.locale, info.nameKey),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          sv.audio.startMusic(); // first touch starts the quiet music (never autoplays)
          sv.audio.sfx('pop');
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => WorldScreen(world: info.id)));
        },
        child: Container(
          width: 150, height: 150,
          decoration: BoxDecoration(
            color: info.color, borderRadius: BorderRadius.circular(40),
            border: Border.all(color: cfg.highContrast ? Colors.black : Colors.white, width: cfg.highContrast ? 6 : 4),
            boxShadow: const [BoxShadow(color: Color(0x33000000), offset: Offset(0, 6))],
          ),
          child: Center(child: ArtWidget(info.icon, size: 100)),
        ),
      ),
    );
  }
}

/// Small, unlabeled for children, needs a 2-second hold AND the typed adult challenge.
class AdultEntry extends StatefulWidget {
  const AdultEntry({super.key, this.light = false});
  final bool light;
  @override
  State<AdultEntry> createState() => _AdultEntryState();
}

class _AdultEntryState extends State<AdultEntry> {
  Timer? _t;
  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sv = AppScope.of(context);
    return Semantics(
      button: true, label: Strings.t(sv.settings.settings.locale, 'a11y_parent'),
      child: Listener(
        onPointerDown: (_) => _t = Timer(const Duration(seconds: 2), () async {
          if (!mounted) return;
          final nav = Navigator.of(context);
          if (await requireAdult(context) && mounted) {
            nav.push(MaterialPageRoute(builder: (_) => const ParentScreen()));
          }
        }),
        onPointerUp: (_) => _t?.cancel(),
        onPointerCancel: (_) => _t?.cancel(),
        child: SizedBox(width: 64, height: 64, child: Icon(Icons.lock_outline, size: 30, color: widget.light ? Colors.white54 : Colors.black38)),
      ),
    );
  }
}
