import 'dart:math';

/// Adult-verification logic (pure Dart, unit-tested).
/// The question is written in WORDS ("twenty-three plus nineteen") and needs a typed numeric
/// answer, so a toddler cannot pass by tapping and a young pre-reader cannot decode it.
/// Three wrong answers trigger a short calm lockout. NEEDS HUMAN ACTION: judge the gate on real
/// devices against current Apple/Google wording before submission.
class ParentalGate {
  ParentalGate({Random? rng, DateTime Function()? now})
      : _rng = rng ?? Random.secure(),
        _now = now ?? DateTime.now {
    newChallenge();
  }
  final Random _rng;
  final DateTime Function() _now;
  static const maxAttempts = 3;
  static const lockout = Duration(seconds: 30);

  late int _answer;
  late String question;

  /// Test only.
  int get debugAnswer => _answer;
  int _failures = 0;
  DateTime _lockedUntil = DateTime.fromMillisecondsSinceEpoch(0);

  bool get isLocked => _now().isBefore(_lockedUntil);
  Duration get remaining => isLocked ? _lockedUntil.difference(_now()) : Duration.zero;

  void newChallenge() {
    final a = 12 + _rng.nextInt(38), b = 12 + _rng.nextInt(38);
    _answer = a + b;
    question = '${numberWords(a)} plus ${numberWords(b)}';
  }

  /// True only for a correct answer while unlocked.
  bool submit(String input) {
    if (isLocked) return false;
    if (int.tryParse(input.trim()) == _answer) {
      _failures = 0;
      return true;
    }
    if (++_failures >= maxAttempts) {
      _failures = 0;
      _lockedUntil = _now().add(lockout);
    }
    newChallenge();
    return false;
  }

  static String numberWords(int n) {
    const ones = ['zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine',
      'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen',
      'eighteen', 'nineteen'];
    const tens = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];
    if (n < 20) return ones[n];
    final o = n % 10;
    return o == 0 ? tens[n ~/ 10] : '${tens[n ~/ 10]}-${ones[o]}';
  }
}
