import 'package:flutter/material.dart';
import 'glass_panel.dart';

class BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const BottomNav({super.key, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: GlassPanel(
        borderRadius: 26,
        blur: 18,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _item(Icons.home_rounded, 'Beranda', 0),
            _item(Icons.download_rounded, 'Update', 1),
            _item(Icons.settings_rounded, 'Pengaturan', 2),
          ],
        ),
      ),
    );
  }

  Widget _item(IconData icon, String label, int i) {
    final active = i == index;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => onChanged(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? const Color(0xFF3FE0FF) : Colors.white70,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: active ? const Color(0xFF3FE0FF) : Colors.white70,
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
