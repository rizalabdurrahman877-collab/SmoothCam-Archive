import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/version_entry.dart';
import '../providers/archive_provider.dart';
import '../widgets/app_background.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_panel.dart';
import '../widgets/smooth_logo.dart';
import '../widgets/version_card.dart';
import 'apk_detail_screen.dart';
import 'upcoming_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pageCtrl = PageController(viewportFraction: 0.94);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ArchiveProvider>().load();
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final archive = context.watch<ArchiveProvider>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(archive: archive),
              Expanded(
                child: archive.loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                        children: [
                          _BannerCarousel(pageCtrl: _pageCtrl),
                          const SizedBox(height: 16),
                          _FilterTabs(archive: archive),
                          const SizedBox(height: 14),
                          if (archive.latestStable != null)
                            VersionCard(
                              entry: archive.latestStable!,
                              onTap: () => _openDetail(archive.latestStable!),
                              onDownload: () => _download(archive.latestStable!),
                            ),
                          if (archive.upcoming != null) ...[
                            const SizedBox(height: 12),
                            _UpcomingStrip(
                              entry: archive.upcoming!,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => UpcomingDetailScreen(
                                    entry: archive.upcoming!,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          const _SectionTitle(
                            title: 'Versi Lainnya',
                            action: 'Lihat Semua',
                          ),
                          const SizedBox(height: 10),
                          ...archive.otherVersions.map(
                            (e) => VersionCard(
                              entry: e,
                              compact: true,
                              onTap: () => _openDetail(e),
                              onDownload: () => _download(e),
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
        index: 0,
        onChanged: (i) {
          if (i == 1) {
            Navigator.of(context).pushNamed('/update');
          } else if (i == 2) {
            Navigator.of(context).pushNamed('/settings');
          }
        },
      ),
    );
  }

  Future<void> _download(VersionEntry entry) async {
    final url = entry.downloadUrl;
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link unduhan belum tersedia.')),
      );
      return;
    }

    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka link GitHub.')),
      );
    }
  }

  void _openDetail(VersionEntry e) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ApkDetailScreen(entry: e)),
    );
  }
}

class _Header extends StatelessWidget {
  final ArchiveProvider archive;
  const _Header({required this.archive});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          const SmoothLogo(size: 42, withPlay: false),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'SmoothCam\nArchive',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
                height: 1.05,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.white),
            onPressed: () => _showSearch(context),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: Colors.white),
            onPressed: () => Navigator.of(context).pushNamed('/update'),
          ),
        ],
      ),
    );
  }

  void _showSearch(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _SearchSheet(archive: archive),
    );
  }
}

class _SearchSheet extends StatefulWidget {
  final ArchiveProvider archive;
  const _SearchSheet({required this.archive});

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF141B4D),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _ctrl,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Cari versi atau nama aplikasi...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => widget.archive.setQuery(v),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  widget.archive.setQuery('');
                  Navigator.pop(context);
                },
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerCarousel extends StatelessWidget {
  final PageController pageCtrl;
  const _BannerCarousel({required this.pageCtrl});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: PageView(
        controller: pageCtrl,
        children: const [
          _Banner(
            title: 'Selamat Datang di\nSmoothCam Archive',
            subtitle: 'Akses semua versi aplikasi\ndengan mudah!',
            icon: Icons.camera_alt_rounded,
          ),
          _Banner(
            title: 'Arsip Lengkap\nSemua Versi',
            subtitle: 'Simpan, unduh, dan nikmati\nsetiap rilis.',
            icon: Icons.archive_rounded,
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  const _Banner({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E2A7A), Color(0xFF3B1E8B), Color(0xFF1A4FCF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3FE0FF).withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(
              icon,
              size: 130,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  final ArchiveProvider archive;
  const _FilterTabs({required this.archive});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _chip(context, 'Semua', null),
        const SizedBox(width: 8),
        _chip(context, 'Rilis Terbaru', ReleaseStatus.stable),
        const SizedBox(width: 8),
        _chip(context, 'Akan Datang', ReleaseStatus.upcoming),
      ],
    );
  }

  Widget _chip(BuildContext context, String label, ReleaseStatus? s) {
    final selected = archive.filterStatus == s;
    return Expanded(
      child: GestureDetector(
        onTap: () => archive.setFilter(s),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFF3FE0FF).withValues(alpha: 0.25)
                : Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? const Color(0xFF3FE0FF)
                  : Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? const Color(0xFF3FE0FF) : Colors.white,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String action;
  const _SectionTitle({required this.title, required this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        Row(
          children: [
            Text(
              action,
              style: const TextStyle(
                color: Color(0xFF3FE0FF),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: Color(0xFF3FE0FF), size: 18),
          ],
        ),
      ],
    );
  }
}

class _UpcomingStrip extends StatelessWidget {
  final VersionEntry entry;
  final VoidCallback onTap;
  const _UpcomingStrip({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassPanel(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7B4DFF), Color(0xFF3FE0FF)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.rocket_launch_rounded,
                  color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Update Akan Datang • v${entry.version}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Ketuk untuk lihat detail',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white70),
          ],
        ),
      ),
    );
  }
}
