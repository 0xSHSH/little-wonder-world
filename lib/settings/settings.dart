import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  const AppSettings({
    this.master = 0.8,
    this.sfx = 0.8,
    this.voice = 1.0,
    this.music = 0.3,
    this.reducedMotion = false,
    this.highContrast = false,
    this.sessionMinutes = 0, // 0 = no limit
    this.difficulty = 0, // 0 = automatic, 1..3 fixed
    this.locale = 'en',
    this.onboarded = false,
  });
  final double master, sfx, voice, music;
  final bool reducedMotion, highContrast;
  final int sessionMinutes, difficulty;
  final String locale;
  final bool onboarded;

  AppSettings copyWith({
    double? master, double? sfx, double? voice, double? music,
    bool? reducedMotion, bool? highContrast,
    int? sessionMinutes, int? difficulty, String? locale, bool? onboarded,
  }) =>
      AppSettings(
        master: master ?? this.master, sfx: sfx ?? this.sfx,
        voice: voice ?? this.voice, music: music ?? this.music,
        reducedMotion: reducedMotion ?? this.reducedMotion,
        highContrast: highContrast ?? this.highContrast,
        sessionMinutes: sessionMinutes ?? this.sessionMinutes,
        difficulty: difficulty ?? this.difficulty,
        locale: locale ?? this.locale,
        onboarded: onboarded ?? this.onboarded,
      );

  Map<String, dynamic> toJson() => {
        'master': master, 'sfx': sfx, 'voice': voice, 'music': music,
        'reducedMotion': reducedMotion, 'highContrast': highContrast,
        'sessionMinutes': sessionMinutes, 'difficulty': difficulty, 'locale': locale,
        'onboarded': onboarded,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    const d = AppSettings();
    double dbl(String k, double def) => ((j[k] as num?)?.toDouble() ?? def).clamp(0.0, 1.0).toDouble();
    return AppSettings(
      master: dbl('master', d.master), sfx: dbl('sfx', d.sfx),
      voice: dbl('voice', d.voice), music: dbl('music', d.music),
      reducedMotion: j['reducedMotion'] as bool? ?? false,
      highContrast: j['highContrast'] as bool? ?? false,
      sessionMinutes: (j['sessionMinutes'] as int? ?? 0).clamp(0, 120).toInt(),
      difficulty: (j['difficulty'] as int? ?? 0).clamp(0, 3).toInt(),
      locale: j['locale'] as String? ?? 'en',
      onboarded: j['onboarded'] as bool? ?? false,
    );
  }
}

/// Local-only progress for the parent overview. No identifiers, no network.
class Stats {
  const Stats({this.totalSeconds = 0, this.activities = const {}});
  final int totalSeconds;
  final Map<String, int> activities;
  Map<String, dynamic> toJson() => {'s': totalSeconds, 'a': activities};
  factory Stats.fromJson(Map<String, dynamic> j) => Stats(
        totalSeconds: j['s'] as int? ?? 0,
        activities: ((j['a'] as Map?) ?? {}).map((k, v) => MapEntry('$k', (v as num).toInt())),
      );
}

class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs) {
    try {
      final s = _prefs.getString('settings_v1');
      if (s != null) settings = AppSettings.fromJson(jsonDecode(s) as Map<String, dynamic>);
      final p = _prefs.getString('stats_v1');
      if (p != null) stats = Stats.fromJson(jsonDecode(p) as Map<String, dynamic>);
    } catch (_) {
      // Corrupt data: fall back to defaults rather than crash a toddler's session.
    }
  }
  final SharedPreferences _prefs;
  AppSettings settings = const AppSettings();
  Stats stats = const Stats();
  int _unsaved = 0;

  void update(AppSettings next) {
    settings = next;
    _prefs.setString('settings_v1', jsonEncode(next.toJson()));
    notifyListeners();
  }

  void recordActivity(String key) {
    final a = Map<String, int>.from(stats.activities)..update(key, (v) => v + 1, ifAbsent: () => 1);
    stats = Stats(totalSeconds: stats.totalSeconds, activities: a);
    _persistStats();
  }

  /// Called each second by the session timer; saves every 15s and never notifies (no rebuild storm).
  void addSecond() {
    stats = Stats(totalSeconds: stats.totalSeconds + 1, activities: stats.activities);
    if (++_unsaved >= 15) _persistStats();
  }

  void flush() => _persistStats();

  void markOnboarded() => update(settings.copyWith(onboarded: true));

  /// Wipes settings and progress back to a fresh install.
  void eraseAll() {
    settings = const AppSettings();
    stats = const Stats();
    _unsaved = 0;
    _prefs.remove('settings_v1');
    _prefs.remove('stats_v1');
    notifyListeners();
  }

  void resetProgress() {
    stats = const Stats();
    _persistStats();
    notifyListeners();
  }

  void _persistStats() {
    _unsaved = 0;
    _prefs.setString('stats_v1', jsonEncode(stats.toJson()));
  }
}
