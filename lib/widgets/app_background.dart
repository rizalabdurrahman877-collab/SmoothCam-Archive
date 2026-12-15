import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A1A5C),
            Color(0xFF1B3C9E),
            Color(0xFF3A1E7A),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -80,
            child: _glow(const Color(0xFF3FE0FF), 260),
          ),
          Positioned(
            bottom: -100,
            left: -60,
            child: _glow(const Color(0xFF7B4DFF), 300),
          ),
          child,
        ],
      ),
    );
  }

  Widget _glow(Color c, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [c.withValues(alpha: 0.35), c.withValues(alpha: 0.0)],
          ),
        ),
      );
}

