import 'package:flutter/material.dart';

class SmoothLogo extends StatelessWidget {
  final double size;
  final bool withPlay;
  const SmoothLogo({super.key, this.size = 64, this.withPlay = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7BD7FF), Color(0xFF4B3BFF), Color(0xFF9B4BFF)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3FE0FF).withValues(alpha: 0.45),
            blurRadius: size * 0.35,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.62,
            height: size * 0.62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [
                  Color(0xFF0A0F2C),
                  Color(0xFF1A1F6B),
                  Color(0xFF6B4BFF),
                ],
                stops: [0.0, 0.65, 1.0],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: size * 0.03,
              ),
            ),
            child: Center(
              child: Container(
                width: size * 0.22,
                height: size * 0.22,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0xFF9B6BFF), Color(0xFF3B1B8B)],
                  ),
                ),
              ),
            ),
          ),
          if (withPlay)
            Positioned(
              right: size * 0.14,
              bottom: size * 0.14,
              child: Icon(
                Icons.play_arrow_rounded,
                color: Colors.white.withValues(alpha: 0.95),
                size: size * 0.34,
              ),
            ),
        ],
      ),
    );
  }
}
