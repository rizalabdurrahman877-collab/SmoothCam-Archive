import 'package:flutter/material.dart';

/// SmoothCam Archive brand mark. Built with Flutter primitives so it stays
/// crisp at launcher, splash, and in-app sizes without extra image packages.
class SmoothLogo extends StatelessWidget {
  final double size;
  final bool withPlay;

  const SmoothLogo({super.key, this.size = 64, this.withPlay = true});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .29),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF48DDFE), Color(0xFF356BFA), Color(0xFF743BDF)],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: .48), width: size * .012),
          boxShadow: [
            BoxShadow(color: const Color(0xFF36CFFF).withValues(alpha: .38), blurRadius: size * .34, spreadRadius: size * .025),
            BoxShadow(color: const Color(0xFF673BFF).withValues(alpha: .28), blurRadius: size * .22, offset: Offset(0, size * .10)),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: size * .10,
              left: size * .15,
              right: size * .15,
              child: Container(
                height: size * .075,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(colors: [Colors.white.withValues(alpha: .48), Colors.white.withValues(alpha: .02)]),
                ),
              ),
            ),
            Container(
              width: size * .67,
              height: size * .67,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE7FCFF), Color(0xFF78DFFF), Color(0xFF3655C9)],
                ),
                boxShadow: [BoxShadow(color: const Color(0xFF06143D).withValues(alpha: .55), blurRadius: size * .12, spreadRadius: size * .012)],
              ),
              padding: EdgeInsets.all(size * .055),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    center: Alignment(-.28, -.34),
                    radius: .92,
                    colors: [Color(0xFF172D70), Color(0xFF07132F), Color(0xFF020817)],
                    stops: [0, .58, 1],
                  ),
                  border: Border.all(color: Colors.white.withValues(alpha: .56), width: size * .018),
                ),
                child: Center(
                  child: Container(
                    width: size * .22,
                    height: size * .22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(colors: [Color(0xFFB8F7FF), Color(0xFF3BB9F7), Color(0xFF4261DF)]),
                      boxShadow: [BoxShadow(color: const Color(0xFF4ADFFF).withValues(alpha: .8), blurRadius: size * .10)],
                    ),
                  ),
                ),
              ),
            ),
            if (withPlay)
              Positioned(
                right: size * .075,
                bottom: size * .075,
                child: Container(
                  width: size * .31,
                  height: size * .31,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [Color(0xFF9A68FF), Color(0xFF5735D8)]),
                    border: Border.all(color: Colors.white.withValues(alpha: .9), width: size * .018),
                    boxShadow: [BoxShadow(color: const Color(0xFF8C5BFF).withValues(alpha: .65), blurRadius: size * .12)],
                  ),
                  child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: size * .23),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
