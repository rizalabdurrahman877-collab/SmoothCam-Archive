import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/version_entry.dart';
import '../providers/archive_provider.dart';
import '../widgets/app_background.dart';
import '../widgets/glass_panel.dart';

class AppFormScreen extends StatefulWidget {
  final VersionEntry? existing;
  const AppFormScreen({super.key, this.existing});

  @override
  State<AppFormScreen> createState() => _AppFormScreenState();
}

class _AppFormScreenState extends State<AppFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _versionCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _sizeCtrl;
  late final TextEditingController _urlCtrl;
  late final TextEditingController _changelogCtrl;
  late final TextEditingController _featuresCtrl;
  late ReleaseStatus _status;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _versionCtrl = TextEditingController(text: e?.version ?? '');
    _nameCtrl = TextEditingController(text: e?.appName ?? 'SmoothCam Archive');
    _sizeCtrl = TextEditingController(text: e?.apkSizeMB.toString() ?? '');
    _urlCtrl = TextEditingController(text: e?.downloadUrl ?? '');
    _changelogCtrl = TextEditingController(text: e?.changelog ?? '');
    _featuresCtrl = TextEditingController(text: e?.features.join(', ') ?? '');
    _status = e?.status ?? ReleaseStatus.stable;
  }

  @override
  void dispose() {
    _versionCtrl.dispose();
    _nameCtrl.dispose();
    _sizeCtrl.dispose();
    _urlCtrl.dispose();
    _changelogCtrl.dispose();
    _featuresCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final features = _featuresCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final entry = VersionEntry(
      id: widget.existing?.id,
      version: _versionCtrl.text.trim(),
      appName: _nameCtrl.text.trim(),
      releaseDate: widget.existing?.releaseDate ?? DateTime.now(),
      status: _status,
      changelog: _changelogCtrl.text.trim().isEmpty
          ? 'Pembaruan terbaru.'
          : _changelogCtrl.text.trim(),
      apkSizeMB: int.tryParse(_sizeCtrl.text.trim()) ?? 0,
      downloadUrl:
          _urlCtrl.text.trim().isEmpty ? null : _urlCtrl.text.trim(),
      rating: widget.existing?.rating ?? 4.8,
      isFavorite: widget.existing?.isFavorite ?? false,
      timeRelease: widget.existing?.timeRelease ?? '15:00 WIB',
      features: features,
    );
    final provider = context.read<ArchiveProvider>();
    if (widget.existing == null) {
      await provider.add(entry);
    } else {
      await provider.update(entry);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: AppBackground(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        isEdit ? 'Edit Aplikasi' : 'Tambah Aplikasi',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2B7BFF), Color(0xFF7B4DFF)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3FE0FF).withValues(alpha: 0.4),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 40),
                  ),
                ),
                const SizedBox(height: 24),
                GlassPanel(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _field(_versionCtrl, 'Versi', hint: 'v6.0',
                          validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                        if (!RegExp(r'^\d+\.\d+(\.\d+)?$')
                            .hasMatch(v.trim())) {
                          return 'Format: 6.0 atau 6.0.1';
                        }
                        return null;
                      }),
                      const SizedBox(height: 12),
                      _field(_nameCtrl, 'Nama Aplikasi',
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Wajib diisi'
                              : null),
                      const SizedBox(height: 12),
                      _field(_sizeCtrl, 'Ukuran APK',
                          hint: 'Contoh: 45 MB', validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                        if (int.tryParse(v.trim()) == null) {
                          return 'Harus berupa angka (MB)';
                        }
                        return null;
                      }),
                      const SizedBox(height: 12),
                      _field(_urlCtrl, 'URL APK', hint: 'https://...'),
                      const SizedBox(height: 12),
                      _field(_changelogCtrl, 'Changelog',
                          maxLines: 3,
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Wajib diisi'
                              : null),
                      const SizedBox(height: 12),
                      _field(_featuresCtrl, 'Fitur Unggulan (pisahkan koma)',
                          hint: 'Akses cepat, Update berkala'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<ReleaseStatus>(
                        initialValue: _status,
                        dropdownColor: const Color(0xFF141B4D),
                        style: const TextStyle(color: Colors.white),
                        decoration: _deco('Status'),
                        items: ReleaseStatus.values
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.name),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _status = v!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                GestureDetector(
                  onTap: _save,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2B7BFF), Color(0xFF4B6BFF)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3FE0FF).withValues(alpha: 0.4),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.save_rounded, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Simpan',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _deco(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.08),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
          borderRadius: BorderRadius.circular(14),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFF3FE0FF)),
          borderRadius: BorderRadius.circular(14),
        ),
      );

  Widget _field(
    TextEditingController ctrl,
    String label, {
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      decoration: _deco(label).copyWith(hintText: hint),
    );
  }
}
