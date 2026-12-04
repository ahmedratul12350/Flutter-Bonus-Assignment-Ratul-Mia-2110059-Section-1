import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ratul_student_management/provider/counter_provider.dart';

class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  Future<void> _confirmReset(BuildContext context, CounterProvider counter) async {
    if (counter.count == 0) return;
    final reset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset counter?'),
        content: const Text('This will set the current counter value back to zero.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Reset')),
        ],
      ),
    );
    if (reset == true) counter.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      appBar: AppBar(
        title: const Text('Counter Demo', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF242238),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Consumer<CounterProvider>(
        builder: (context, counter, _) {
          final count = counter.count;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 30),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF5542A8), Color(0xFF8A65D6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(30)),
                          child: const Text('PROVIDER STATE MANAGEMENT', style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(height: 22),
                        const Text('Current count', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 8),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                          child: Text('$count', key: ValueKey(count), style: const TextStyle(color: Colors.white, fontSize: 68, fontWeight: FontWeight.w800, height: 1.1)),
                        ),
                        const SizedBox(height: 10),
                        Text(count == 0 ? 'Ready to start counting' : count > 0 ? 'You have increased the counter' : 'The counter is below zero', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _CounterButton(label: 'Decrease', icon: Icons.remove_rounded, color: const Color(0xFFDB6B73), onPressed: counter.decrement)),
                      const SizedBox(width: 12),
                      Expanded(child: _CounterButton(label: 'Increase', icon: Icons.add_rounded, color: const Color(0xFF25866A), onPressed: counter.increment)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: count == 0 ? null : () => _confirmReset(context, counter),
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: const Text('Reset counter'),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), foregroundColor: const Color(0xFF625B78), side: const BorderSide(color: Color(0xFFDAD7E4)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEAE8F0))),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF6B55C7)),
                        SizedBox(width: 11),
                        Expanded(child: Text('This counter demonstrates Provider. The CounterProvider stores the value and calls notifyListeners() so the interface rebuilds whenever the value changes. The value is temporary and resets when the app process restarts.', style: TextStyle(color: Color(0xFF777486), fontSize: 12, height: 1.45))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  const _CounterButton({required this.label, required this.icon, required this.color, required this.onPressed});

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: FilledButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
    );
  }
}
