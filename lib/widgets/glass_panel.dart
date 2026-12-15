import 'package:flutter/material.dart';

/// Lightweight Liquid Glass surface.
/// Uses translucent gradients and a fine border instead of BackdropFilter,
/// avoiding continuous GPU blur work on low-end Android devices.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double blur;
  final Color? tint;
  final Gradient? gradient;
  final bool border;

  const GlassPanel({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 22,
    this.blur = 0,
    this.tint,
    this.gradient,
    this.border = true,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: tint ?? const Color(0x1FFFFFFF),
          gradient: gradient ??
              LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (tint ?? const Color(0x26FFFFFF)),
                  const Color(0x0DFFFFFF),
                  const Color(0x140B1538),
                ],
              ),
          borderRadius: BorderRadius.circular(borderRadius),
          border: border
              ? Border.all(color: const Color(0x42FFFFFF), width: 1)
              : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
