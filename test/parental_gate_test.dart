import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_wonder_world/parent/parental_gate.dart';

void main() {
  test('number words', () {
    expect(ParentalGate.numberWords(0), 'zero');
    expect(ParentalGate.numberWords(7), 'seven');
    expect(ParentalGate.numberWords(19), 'nineteen');
    expect(ParentalGate.numberWords(20), 'twenty');
    expect(ParentalGate.numberWords(43), 'forty-three');
    expect(ParentalGate.numberWords(98), 'ninety-eight');
  });

  test('questions need reading and adding, with answers in 24..98', () {
    for (var i = 0; i < 300; i++) {
      final g = ParentalGate(rng: Random(i));
      expect(g.question, contains(' plus '));
      expect(g.question, isNot(matches(RegExp(r'\d'))));
      expect(g.debugAnswer, inInclusiveRange(24, 98));
    }
  });

  test('right answer passes, wrong answer gets a new question', () {
    final g = ParentalGate(rng: Random(1));
    expect(g.submit('${g.debugAnswer + 1}'), isFalse);
    expect(g.submit(' ${g.debugAnswer} '), isTrue);
    expect(g.submit(''), isFalse);
    expect(g.submit('abc'), isFalse);
  });

  test('three failures lock for 30 s, even a correct answer fails while locked, then it unlocks', () {
    var now = DateTime(2026, 1, 1);
    final g = ParentalGate(rng: Random(2), now: () => now);
    for (var i = 0; i < 3; i++) {
      expect(g.submit('abc'), isFalse);
    }
    expect(g.isLocked, isTrue);
    expect(g.remaining.inSeconds, inInclusiveRange(29, 30));
    expect(g.submit('${g.debugAnswer}'), isFalse);
    now = now.add(const Duration(seconds: 31));
    expect(g.isLocked, isFalse);
    expect(g.submit('${g.debugAnswer}'), isTrue);
  });
}
