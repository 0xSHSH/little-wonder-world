import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_services.dart';
import '../localization/strings.dart';
import 'parental_gate.dart';

/// Pushes the gate; resolves true only if an adult passed it.
Future<bool> requireAdult(BuildContext context) async {
  final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const GateScreen()));
  return ok == true;
}

class GateScreen extends StatefulWidget {
  const GateScreen({super.key, this.gate});
  final ParentalGate? gate;
  @override
  State<GateScreen> createState() => _GateScreenState();
}

class _GateScreenState extends State<GateScreen> {
  late final ParentalGate gate = widget.gate ?? ParentalGate();
  String input = '';
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _tap(String d) => setState(() => input = input.length < 3 ? input + d : input);

  void _submit() {
    if (gate.submit(input)) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => input = '');
    if (gate.isLocked) {
      _t = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!gate.isLocked) t.cancel();
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppScope.of(context).settings.settings.locale;
    String s(String k) => Strings.t(loc, k);
    // Deliberately plain, adult-looking styling: different from the child world.
    return Scaffold(
      backgroundColor: const Color(0xFF263238),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Align(alignment: Alignment.centerRight,
                    child: IconButton(icon: const Icon(Icons.close, color: Colors.white), tooltip: s('close'),
                        onPressed: () => Navigator.of(context).pop(false))),
                Text(s('gateTitle'), style: const TextStyle(color: Colors.white, fontSize: 24)),
                const SizedBox(height: 12),
                if (gate.isLocked)
                  Text('${s('gateLocked')} (${gate.remaining.inSeconds}s)',
                      style: const TextStyle(color: Colors.amber, fontSize: 18), textAlign: TextAlign.center)
                else ...[
                  Text(gate.question, style: const TextStyle(color: Colors.white, fontSize: 20), textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(s('gateHelp'), style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 12),
                  Text(input.isEmpty ? '–' : input, style: const TextStyle(color: Colors.white, fontSize: 40)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
                    for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'])
                      SizedBox(width: 64, height: 56, child: OutlinedButton(
                          onPressed: () => _tap(d), child: Text(d, style: const TextStyle(fontSize: 22, color: Colors.white)))),
                    SizedBox(width: 64, height: 56, child: OutlinedButton(
                        onPressed: () => setState(() => input = ''), child: const Icon(Icons.backspace_outlined, color: Colors.white))),
                    SizedBox(width: 64, height: 56, child: FilledButton(
                        onPressed: input.isEmpty ? null : _submit, child: const Icon(Icons.check))),
                  ]),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
