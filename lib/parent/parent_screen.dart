import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_services.dart';
import '../core/config.dart';
import '../localization/strings.dart';
import '../settings/settings.dart';
import '../worlds/world_def.dart';

/// Reached only through the parental gate. Plain Material look, clearly not the child world.
class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sv = AppScope.of(context);
    return Theme(
      data: ThemeData(colorSchemeSeed: const Color(0xFF455A64), useMaterial3: true),
      child: ListenableBuilder(
        listenable: sv.settings,
        builder: (context, _) {
          final st = sv.settings.settings;
          final stats = sv.settings.stats;
          String s(String k, {Map<String, String> a = const {}}) => Strings.t(st.locale, k, args: a);
          void set(AppSettings n) => sv.settings.update(n);
          int count(String key) => stats.activities[key] ?? 0;
          final explored = {for (final g in gameInfos.values) if (count(g.statKey) > 0) g.cat};
          Widget slider(String k, double v, void Function(double) f) => ListTile(
              title: Text(s(k)),
              subtitle: Slider(value: v, onChanged: f, semanticFormatterCallback: (x) => '${(x * 100).round()} %'));
          Future<void> confirmErase() async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                content: Text(s('confirmErase')),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s('cancel'))),
                  FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s('erase'))),
                ],
              ),
            );
            if (ok == true) sv.settings.eraseAll();
          }

          return Scaffold(
            appBar: AppBar(title: Text(s('parentArea'))),
            body: ListView(padding: const EdgeInsets.all(12), children: [
              Text(s('progress'), style: Theme.of(context).textTheme.titleMedium),
              ListTile(title: Text(s('totalTime')), trailing: Text(s('minutes', a: {'n': '${(stats.totalSeconds / 60).round()}'}))),
              ListTile(title: Text(s('worldsVisited')),
                  subtitle: Text([for (final w in worldInfos.values) if (count(w.statKey) > 0) s(w.nameKey)].join(', '))),
              ListTile(title: Text(s('gamesPlayed')), subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final g in gameInfos.values) Text('${s(g.nameKey)}: ${count(g.statKey)}'),
              ])),
              ListTile(title: Text(s('categories')), subtitle: Text(explored.map((c) => s('cat_${c.name}')).join(', '))),
              const Divider(),
              slider('sound', st.master, (v) => set(st.copyWith(master: v))),
              slider('sfx', st.sfx, (v) => set(st.copyWith(sfx: v))),
              slider('voice', st.voice, (v) => set(st.copyWith(voice: v))),
              slider('music', st.music, (v) => set(st.copyWith(music: v))),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(s('voiceNote'), style: Theme.of(context).textTheme.bodySmall)),
              SwitchListTile(title: Text(s('reducedMotion')), value: st.reducedMotion, onChanged: (v) => set(st.copyWith(reducedMotion: v))),
              SwitchListTile(title: Text(s('highContrast')), value: st.highContrast, onChanged: (v) => set(st.copyWith(highContrast: v))),
              ListTile(
                title: Text(s('sessionLength')),
                trailing: DropdownButton<int>(
                  value: const [0, 5, 10, 15, 20, 30].contains(st.sessionMinutes) ? st.sessionMinutes : 0,
                  items: [
                    DropdownMenuItem(value: 0, child: Text(s('noLimit'))),
                    for (final m in [5, 10, 15, 20, 30]) DropdownMenuItem(value: m, child: Text(s('minutes', a: {'n': '$m'}))),
                  ],
                  onChanged: (v) => set(st.copyWith(sessionMinutes: v)),
                ),
              ),
              ListTile(
                title: Text(s('difficulty')),
                trailing: DropdownButton<int>(value: st.difficulty, items: [
                  DropdownMenuItem(value: 0, child: Text(s('auto'))),
                  for (final d in [1, 2, 3]) DropdownMenuItem(value: d, child: Text('$d')),
                ], onChanged: (v) => set(st.copyWith(difficulty: v))),
              ),
              ListTile(
                title: Text(s('language')),
                trailing: DropdownButton<String>(
                  value: Strings.supported.contains(st.locale) ? st.locale : 'en',
                  items: [for (final l in Strings.supported) DropdownMenuItem(value: l, child: Text(Strings.languageName(l)))],
                  onChanged: (v) => set(st.copyWith(locale: v)),
                ),
              ),
              ListTile(title: Text(s('startNew')), leading: const Icon(Icons.restart_alt), onTap: sv.session.restart),
              ListTile(title: Text(s('resetData')), leading: const Icon(Icons.delete_outline), onTap: sv.settings.resetProgress),
              ListTile(title: Text(s('eraseAll')), leading: const Icon(Icons.delete_forever_outlined), onTap: confirmErase),
              for (final key in ['privacy', 'support'])
                ListTile(
                  title: Text(s(key)),
                  leading: Icon(key == 'privacy' ? Icons.privacy_tip_outlined : Icons.help_outline),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (c) => AlertDialog(
                      scrollable: true,
                      title: Text(s(key)),
                      content: Text(s('${key}Body')),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c),
                          child: Text(MaterialLocalizations.of(c).closeButtonLabel)),
                      ],
                    ),
                  ),
                ),
              if (Config.privacyUrl.isNotEmpty)
                ListTile(title: Text(s('privacyWeb')), leading: const Icon(Icons.privacy_tip_outlined),
                    onTap: () => launchUrl(Uri.parse(Config.privacyUrl), mode: LaunchMode.externalApplication)),
              if (Config.supportUrl.isNotEmpty)
                ListTile(title: Text(s('supportWeb')), leading: const Icon(Icons.help_outline),
                    onTap: () => launchUrl(Uri.parse(Config.supportUrl), mode: LaunchMode.externalApplication)),
              Padding(padding: const EdgeInsets.all(12), child: Text(s('noData'), style: Theme.of(context).textTheme.bodySmall)),
            ]),
          );
        },
      ),
    );
  }
}
