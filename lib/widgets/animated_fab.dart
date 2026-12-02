import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Floating action button with:
///  • a press-down scale micro-interaction (via [Listener], so the button's
///    own tap handling stays intact),
///  • a staggered entrance animation from flutter_animate.
class AnimatedFAB extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const AnimatedFAB({
    super.key,
    required this.label,
    this.icon = Icons.add,
    required this.onPressed,
  });

  @override
  State<AnimatedFAB> createState() => _AnimatedFABState();
}

class _AnimatedFABState extends State<AnimatedFAB> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: FloatingActionButton.extended(
          onPressed: widget.onPressed,
          icon: Icon(widget.icon),
          label: Text(
            widget.label,
            style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.3),
          ),
        )
            .animate()
            .fadeIn(duration: 350.ms, delay: 250.ms)
            .slideY(begin: 0.6, end: 0, duration: 350.ms, delay: 250.ms),
      ),
    );
  }
}
