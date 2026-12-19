import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_wonder_world/audio/voice_lines.dart';

void main() {
 TestWidgetsFlutterBinding.ensureInitialized();
 test('English prompts and music are included in the offline bundle', () async {
   for (final name in [
     'music/theme',
     for (final line in VoiceLines.all()) 'voice/en/${line.key}',
   ]) {
     final data = await rootBundle.load('assets/audio/$name.mp3');
     expect(data.lengthInBytes, greaterThan(1000), reason: name);
   }
 });
}
