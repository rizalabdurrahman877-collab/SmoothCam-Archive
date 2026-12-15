import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/archive_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/app_background.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_panel.dart';
import 'manage_apps_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final archive = context.watch<ArchiveProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Pengaturan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_rounded,
                          color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                  children: [
                    _adminTile(context, settings),
                    const SizedBox(height: 14),
                    GlassPanel(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          _menuTile(
                            context,
                            icon: Icons.grid_view_rounded,
                            color: const Color(0xFF3FE0FF),
                            title: 'Kelola Aplikasi',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ManageAppsScreen(),
                              ),
                            ),
                          ),
                          _divider(),
                          _menuTile(
                            context,
                            icon: Icons.campaign_rounded,
                            color: const Color(0xFFFFB020),
                            title: 'Kelola Pengumuman',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ManageAppsScreen(),
                              ),
                            ),
                          ),
                          _divider(),
                          _menuTile(
                            context,
                            icon: Icons.bar_chart_rounded,
                            color: const Color(0xFFFF6B9A),
                            title: 'Lihat Laporan',
                            onTap: () => _showReport(context, archive),
                          ),
                          _divider(),
                          _menuTile(
                            context,
                            icon: Icons.info_rounded,
                            color: const Color(0xFF7B4DFF),
                            title: 'Tentang Aplikasi',
                            onTap: () => _showAbout(context),
                          ),
                          _divider(),
                          _menuTile(
                            context,
                            icon: Icons.language_rounded,
                            color: const Color(0xFF3FE0FF),
                            title: 'Bahasa / Language',
                            subtitle: settings.language,
                            onTap: () => _showLanguage(context, settings),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GlassPanel(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tema',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                icon: Icon(Icons.brightness_auto),
                                label: Text('Sistem'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                icon: Icon(Icons.light_mode),
                                label: Text('Terang'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                icon: Icon(Icons.dark_mode),
                                label: Text('Gelap'),
                              ),
                            ],
                            selected: {settings.themeMode},
                            onSelectionChanged: (s) =>
                                settings.setThemeMode(s.first),
                            style: ButtonStyle(
                              foregroundColor: WidgetStateProperty.all(
                                  Colors.white),
                              backgroundColor: WidgetStateProperty.all(
                                  Colors.white.withValues(alpha: 0.1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => _showLogout(context, settings),
                      child: const GlassPanel(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout_rounded, color: Colors.white),
                            SizedBox(width: 10),
                            Text(
                              'Logout',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNav(
        index: 2,
        onChanged: (i) {
          if (i == 0) {
            Navigator.popUntil(context, (r) => r.isFirst);
          } else if (i == 1) {
            Navigator.pushReplacementNamed(context, '/update');
          }
        },
      ),
    );
  }

  Widget _divider() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Divider(
          color: Colors.white.withValues(alpha: 0.10),
          height: 1,
          thickness: 1,
        ),
      );

  Widget _adminTile(BuildContext context, SettingsProvider settings) {
    final isAdmin = settings.isAdmin;
    return GestureDetector(
      onTap: () => _toggleAdmin(context, settings),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isAdmin
                ? [const Color(0xFF3B1E8B), const Color(0xFF1A4FCF)]
                : [const Color(0xFF1B2A5C), const Color(0xFF1A2F6B)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isAdmin
                      ? [const Color(0xFFFFD700), const Color(0xFFFFB020)]
                      : [
                          Colors.white.withValues(alpha: 0.2),
                          Colors.white.withValues(alpha: 0.1),
                        ],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.workspace_premium_rounded,
                color: isAdmin ? const Color(0xFF3A1F00) : Colors.white70,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mode Admin',
                    style: TextStyle(
                      color: isAdmin ? const Color(0xFFFFD700) : Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Kelola aplikasi, pengumuman dan lainnya.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isAdmin
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: isAdmin,
              onChanged: (_) => _toggleAdmin(context, settings),
              activeThumbColor: const Color(0xFF3FE0FF),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleAdmin(
      BuildContext context, SettingsProvider settings) async {
    if (settings.isAdmin) {
      await settings.setRole(UserRole.user);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mode Admin dinonaktifkan'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const _AdminPasswordDialog(),
    );

    if (result == true && context.mounted) {
      await settings.setRole(UserRole.admin);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mode Admin aktif'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _menuTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  void _showReport(BuildContext context, ArchiveProvider archive) {
    final totalVersions = archive.versions.length;
    final stable =
        archive.versions.where((v) => v.status.name == 'stable').length;
    final upcoming =
        archive.versions.where((v) => v.status.name == 'upcoming').length;
    final totalMB =
        archive.versions.fold<int>(0, (a, b) => a + b.apkSizeMB);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF141B4D),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Laporan Arsip',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _reportRow('Total versi', '$totalVersions'),
            _reportRow('Versi stabil', '$stable'),
            _reportRow('Akan datang', '$upcoming'),
            _reportRow('Total ukuran', '$totalMB MB'),
            _reportRow('Total pengumuman', '${archive.announcements.length}'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'SmoothCam Archive',
      applicationVersion: 'v1.0.0',
      applicationIcon: const Icon(Icons.camera_alt_rounded, size: 48),
      applicationLegalese: 'Simpan • Unduh • Nikmati',
      children: const [
        Text(
          'Aplikasi arsip riwayat versi SmoothCam. Menyimpan semua versi aplikasi dengan aman dan mudah diakses.',
        ),
      ],
    );
  }

  void _showLanguage(BuildContext context, SettingsProvider settings) {
    final langs = ['Indonesia', 'English'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF141B4D),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bahasa / Language',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ...langs.map(
              (l) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l, style: const TextStyle(color: Colors.white)),
                trailing: settings.language == l
                    ? const Icon(Icons.check_circle_rounded,
                        color: Color(0xFF3FE0FF))
                    : null,
                onTap: () {
                  settings.setLanguage(l);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLogout(
      BuildContext context, SettingsProvider settings) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141B4D),
        title: const Text('Logout', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Logout akan menonaktifkan Mode Admin dan kembali ke mode pengguna.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await settings.setRole(UserRole.user);
      if (context.mounted) {
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    }
  }
}

class _AdminPasswordDialog extends StatefulWidget {
  const _AdminPasswordDialog();

  @override
  State<_AdminPasswordDialog> createState() => _AdminPasswordDialogState();
}

class _AdminPasswordDialogState extends State<_AdminPasswordDialog> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final input = _ctrl.text.trim();
    if (input == '1234') {
      Navigator.pop(context, true);
    } else {
      setState(() => _error = 'Kode admin salah');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF141B4D),
      title: const Text('Aktifkan Mode Admin',
          style: TextStyle(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Masukkan kode admin untuk melanjutkan. (Demo: 1234)',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Kode Admin',
              hintStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.08),
              errorText: _error,
              errorStyle: const TextStyle(color: Colors.redAccent),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: _submit,
          child: const Text('Aktifkan'),
        ),
      ],
    );
  }
}
