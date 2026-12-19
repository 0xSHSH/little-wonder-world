import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:little_wonder_world/settings/settings.dart';
import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('settings', () {
    test('persist across restarts', () async {
      SharedPreferences.setMockInitialValues({});
      final c = SettingsController(await SharedPreferences.getInstance());
      c.update(c.settings.copyWith(sessionMinutes: 10, reducedMotion: true, highContrast: true, difficulty: 2));
      c.markOnboarded();
      final again = SettingsController(await SharedPreferences.getInstance());
      expect(again.settings.sessionMinutes, 10);
      expect(again.settings.reducedMotion, isTrue);
      expect(again.settings.highContrast, isTrue);
      expect(again.settings.difficulty, 2);
      expect(again.settings.onboarded, isTrue);
    });

    test('corrupt or out-of-range data falls back safely', () async {
      SharedPreferences.setMockInitialValues({'settings_v1': '{not json', 'stats_v1': '[]'});
      final bad = SettingsController(await SharedPreferences.getInstance());
      expect(bad.settings.sessionMinutes, 0);
      final s = AppSettings.fromJson({'master': 9, 'sessionMinutes': 9999, 'difficulty': -4});
      expect(s.master, 1.0);
      expect(s.sessionMinutes, 120);
      expect(s.difficulty, 0);
    });

    test('progress is recorded, persisted, reset and fully erased', () async {
      SharedPreferences.setMockInitialValues({});
      final c = SettingsController(await SharedPreferences.getInstance());
      c.recordActivity('game:find');
      c.recordActivity('game:find');
      c.recordActivity('world:meadow');
      for (var i = 0; i < 20; i++) {
        c.addSecond();
      }
      c.flush();
      final again = SettingsController(await SharedPreferences.getInstance());
      expect(again.stats.activities['game:find'], 2);
      expect(again.stats.totalSeconds, 20);
      c.update(c.settings.copyWith(reducedMotion: true));
      c.resetProgress();
      expect(c.stats.activities, isEmpty);
      expect(c.settings.reducedMotion, isTrue); // reset progress keeps settings
      c.eraseAll();
      expect(c.settings.reducedMotion, isFalse);
      final fresh = SettingsController(await SharedPreferences.getInstance());
      expect(fresh.stats.totalSeconds, 0);
      expect(fresh.settings.onboarded, isFalse);
    });
  });

  group('session timer', () {
    test('ends exactly at the limit, restarts, and counts only foreground time', () async {
      final env = await makeEnv();
      final s = env.sv.session;
      env.settings.update(env.settings.settings.copyWith(sessionMinutes: 1));
      var notified = 0;
      s.addListener(() => notified++);
      for (var i = 0; i < 59; i++) {
        s.tick();
      }
      expect(s.ended, isFalse);
      s.tick();
      expect(s.ended, isTrue);
      expect(notified, 1);
      s.tick(); // no-op once ended
      expect(env.settings.stats.totalSeconds, 60);
      s.restart();
      expect(s.ended, isFalse);
      expect(s.elapsed, 0);

      s.didChangeAppLifecycleState(AppLifecycleState.paused);
      s.tick();
      expect(env.settings.stats.totalSeconds, 60);
      s.didChangeAppLifecycleState(AppLifecycleState.resumed);
      s.tick();
      expect(env.settings.stats.totalSeconds, 61);
    });

    test('no limit never ends', () async {
      final env = await makeEnv();
      for (var i = 0; i < 5000; i++) {
        env.sv.session.tick();
      }
      expect(env.sv.session.ended, isFalse);
    });
  });
}
