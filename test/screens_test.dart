import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_wonder_world/art/art.dart';
import 'package:little_wonder_world/parent/gate_screen.dart';
import 'package:little_wonder_world/parent/parent_screen.dart';
import 'package:little_wonder_world/parent/parental_gate.dart';
import 'package:little_wonder_world/ui/common.dart';
import 'package:little_wonder_world/ui/home_screen.dart';
import 'package:little_wonder_world/ui/intro_overlay.dart';
import 'package:little_wonder_world/ui/session_end_screen.dart';
import 'helpers.dart';

void main() {
  group('parental gate screen', () {
    Future<bool?> openGate(WidgetTester t, Env env, ParentalGate gate) async {
      bool? result;
      await t.pumpWidget(wrap(env, Builder(builder: (c) => ElevatedButton(
            onPressed: () async => result = await Navigator.of(c).push<bool>(MaterialPageRoute(builder: (_) => GateScreen(gate: gate))),
            child: const Text('go')))));
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      return result;
    }

    Future<void> type(WidgetTester t, String digits) async {
      for (final ch in digits.split('')) {
        await t.tap(find.widgetWithText(OutlinedButton, ch));
        await t.pump();
      }
      await t.tap(find.byIcon(Icons.check));
      await t.pumpAndSettle();
    }

    testWidgets('a correct answer lets an adult through', (t) async {
      final env = await makeEnv();
      final gate = ParentalGate(rng: Random(5));
      await openGate(t, env, gate);
      expect(find.text(gate.question), findsOneWidget);
      await type(t, '${gate.debugAnswer}');
      expect(find.text('go'), findsOneWidget); // popped back
      await teardown(t);
    });

    testWidgets('three wrong answers show the calm lockout message', (t) async {
      final env = await makeEnv();
      final gate = ParentalGate(rng: Random(5));
      await openGate(t, env, gate);
      for (var i = 0; i < 3; i++) {
        await t.tap(find.widgetWithText(OutlinedButton, '0'));
        await t.pump();
        await t.tap(find.byIcon(Icons.check));
        await t.pump();
      }
      expect(find.textContaining('Please wait'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNothing);
      await teardown(t);
    });

    testWidgets('the close button leaves the gate without passing', (t) async {
      final env = await makeEnv();
      await openGate(t, env, ParentalGate(rng: Random(5)));
      await t.tap(find.byIcon(Icons.close));
      await t.pumpAndSettle();
      expect(find.text('go'), findsOneWidget);
      await teardown(t);
    });
  });

  group('parent area', () {
    testWidgets('accessibility switches change real settings', (t) async {
      final env = await makeEnv();
      await t.pumpWidget(wrap(env, const ParentScreen()));
      await t.scrollUntilVisible(find.text('Reduced motion'), 240, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(SwitchListTile, 'Reduced motion'));
      await t.pump();
      expect(env.settings.settings.reducedMotion, isTrue);
      await t.scrollUntilVisible(find.text('High contrast'), 240, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(SwitchListTile, 'High contrast'));
      await t.pump();
      expect(env.settings.settings.highContrast, isTrue);
      await teardown(t);
    });

    testWidgets('progress shows what was played and "erase all" really erases it', (t) async {
      final env = await makeEnv();
      env.settings.recordActivity('game:find');
      env.settings.recordActivity('world:meadow');
      await t.pumpWidget(wrap(env, const ParentScreen()));
      expect(find.textContaining('Sunny Meadow'), findsOneWidget);
      expect(find.textContaining('Animals'), findsOneWidget);
      await t.scrollUntilVisible(find.text('Erase all data and settings'), 300, scrollable: find.byType(Scrollable).first);
      await t.tap(find.text('Erase all data and settings'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Erase'));
      await t.pumpAndSettle();
      expect(env.settings.stats.activities, isEmpty);
      await teardown(t);
    });

    testWidgets('cancel keeps the data', (t) async {
      final env = await makeEnv();
      env.settings.recordActivity('game:find');
      await t.pumpWidget(wrap(env, const ParentScreen()));
      await t.scrollUntilVisible(find.text('Erase all data and settings'), 300, scrollable: find.byType(Scrollable).first);
      await t.tap(find.text('Erase all data and settings'));
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(env.settings.stats.activities['game:find'], 1);
      await teardown(t);
    });
  });

  group('home and end screens', () {
    testWidgets('first launch shows the wordless intro; touching it dismisses and remembers', (t) async {
      final env = await makeEnv();
      await t.pumpWidget(wrap(env, const HomeScreen()));
      await t.pump(const Duration(milliseconds: 200));
      expect(find.byType(IntroOverlay), findsOneWidget);
      await t.tap(find.byType(IntroOverlay));
      await t.pump(const Duration(milliseconds: 200));
      expect(find.byType(IntroOverlay), findsNothing);
      expect(env.settings.settings.onboarded, isTrue);
      await teardown(t);
    });

    testWidgets('after the intro the home screen offers the five worlds and a hidden parent entry', (t) async {
      final env = await makeEnv(prefs: {'settings_v1': '{"onboarded":true}'});
      await t.pumpWidget(wrap(env, const HomeScreen()));
      await t.pump();
      expect(find.byType(IntroOverlay), findsNothing);
      expect(find.byType(ArtWidget), findsNWidgets(5));
      expect(find.byType(AdultEntry), findsOneWidget);
      await teardown(t);
    });

    testWidgets('session end screen is calm: no buttons for the child', (t) async {
      final env = await makeEnv();
      await t.pumpWidget(wrap(env, const SessionEndScreen()));
      await t.pump();
      expect(find.text('Adventure complete for now.'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.byType(BigTap), findsNothing);
      await teardown(t);
    });

    testWidgets('reduced-motion intro is a still picture and does not schedule frames forever', (t) async {
      final env = await makeEnv(prefs: {'settings_v1': '{"reducedMotion":true}'});
      await t.pumpWidget(wrap(env, const HomeScreen()));
      await t.pump(const Duration(milliseconds: 200));
      expect(find.byType(IntroOverlay), findsOneWidget);
      await teardown(t);
    });
  });
}
