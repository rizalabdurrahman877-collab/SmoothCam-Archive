import 'package:flutter/material.dart';
import '../models/version_entry.dart';

class StatusBadge extends StatelessWidget {
  final ReleaseStatus status;
  const StatusBadge({super.key, required this.status});

  Color _color() {
    switch (status) {
      case ReleaseStatus.stable:
        return const Color(0xFF3FE0FF);
      case ReleaseStatus.beta:
        return const Color(0xFFFFB020);
      case ReleaseStatus.upcoming:
        return const Color(0xFFB06BFF);
    }
  }

  String _label() {
    switch (status) {
      case ReleaseStatus.stable:
        return 'Stabil';
      case ReleaseStatus.beta:
        return 'Beta';
      case ReleaseStatus.upcoming:
        return 'Coming Soon';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.6)),
      ),
      child: Text(
        _label(),
        style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
