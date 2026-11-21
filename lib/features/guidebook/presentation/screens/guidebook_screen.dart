// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../data/guidebook_api.dart';
import '../../models/guidebook.dart';
import '../widgets/guidebook_image.dart';
import 'guidebook_detail_screen.dart';

class GuidebookScreen extends StatefulWidget {
  const GuidebookScreen({
    required this.repository,
    required this.userRole,
    this.userName,
    this.onLogout,
    super.key,
  });

  final GuidebookRepository repository;
  final String userRole;
  final String? userName;
  final Future<void> Function()? onLogout;

  @override
  State<GuidebookScreen> createState() => _GuidebookScreenState();
}

class _GuidebookScreenState extends State<GuidebookScreen> {
  final _searchController = TextEditingController();
  late Future<List<Guidebook>> _guidebooksFuture;
  String _query = '';

  String get _categoryLabel => _guidebookCategoryName(widget.userRole);

  @override
  void initState() {
    super.initState();
    _guidebooksFuture = widget.repository.getGuidebooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _guidebooksFuture = widget.repository.getGuidebooks();
    });
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu masuk kembali untuk melanjutkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (shouldLogout != true) return;
    try {
      await widget.onLogout?.call();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal keluar: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: const Text(
          'Guide Book',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
          if (widget.onLogout != null)
            IconButton(
              tooltip: 'Keluar',
              onPressed: _confirmLogout,
              icon: const Icon(Icons.logout_rounded),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.userRole == 'superadmin'
                        ? 'Semua panduan'
                        : 'Panduan $_categoryLabel',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF1E293B),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (widget.userName != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Masuk sebagai ${widget.userName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF64748B),
                          ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    widget.userRole == 'superadmin'
                        ? 'Anda dapat melihat panduan dari semua kategori.'
                        : 'Panduan yang ditampilkan sesuai kategori akun $_categoryLabel.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF64748B),
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Cari panduan...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFF2563EB)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Guidebook>>(
                future: _guidebooksFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return _MessageState(
                      icon: Icons.wifi_off_rounded,
                      title: 'Panduan belum dapat dimuat',
                      message: 'Periksa koneksi internet, lalu coba lagi.',
                      actionLabel: 'Coba lagi',
                      onAction: _reload,
                    );
                  }

                  final guidebooks = snapshot.data ?? const <Guidebook>[];
                  final filteredGuidebooks = guidebooks
                      .where(
                        (guidebook) =>
                            guidebook.judul
                                .toLowerCase()
                                .contains(_query.toLowerCase()) ||
                            guidebook.konten
                                .toLowerCase()
                                .contains(_query.toLowerCase()),
                      )
                      .toList(growable: false);

                  if (filteredGuidebooks.isEmpty) {
                    return _MessageState(
                      icon: guidebooks.isEmpty
                          ? Icons.menu_book_outlined
                          : Icons.search_off_rounded,
                      title: guidebooks.isEmpty
                          ? 'Belum ada panduan'
                          : 'Panduan tidak ditemukan',
                      message: guidebooks.isEmpty
                          ? widget.userRole == 'superadmin'
                              ? 'Panduan akan muncul di sini setelah tersedia.'
                              : 'Belum ada panduan untuk kategori $_categoryLabel.'
                          : 'Coba gunakan kata kunci yang berbeda.',
                      actionLabel:
                          guidebooks.isEmpty ? null : 'Hapus pencarian',
                      onAction: guidebooks.isEmpty
                          ? null
                          : () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                    itemCount: filteredGuidebooks.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) => _GuidebookCard(
                      guidebook: filteredGuidebooks[index],
                      repository: widget.repository,
                      showCategory: widget.userRole == 'superadmin',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => GuidebookDetailScreen(
                            guidebookId: filteredGuidebooks[index].id,
                            repository: widget.repository,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _guidebookCategoryName(String role) {
  switch (role) {
    case 'operator':
      return 'Operator';
    case 'pimpinan_unit':
      return 'Pimpinan Unit';
    case 'tim_sakip':
      return 'Tim SAKIP';
    case 'spi':
      return 'SPI';
    case 'kpa':
      return 'KPA';
    case 'superadmin':
      return 'Semua Kategori';
    default:
      return role;
  }
}

class _GuidebookCard extends StatelessWidget {
  const _GuidebookCard({
    required this.guidebook,
    required this.repository,
    required this.showCategory,
    required this.onTap,
  });

  final Guidebook guidebook;
  final GuidebookRepository repository;
  final bool showCategory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              GuidebookImage(
                repository: repository,
                imagePath: guidebook.gambar,
                height: 76,
                width: 76,
                borderRadius: 14,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guidebook.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: const Color(0xFF1E293B),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 7),
                    if (showCategory && guidebook.kategori != null) ...[
                      const SizedBox(height: 5),
                      Text(
                        _guidebookCategoryName(guidebook.kategori!),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: const Color(0xFF2563EB),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                    if (guidebook.konten.isNotEmpty)
                      Text(
                        guidebook.konten,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF64748B),
                              height: 1.45,
                            ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: const Color(0xFF2563EB)),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF64748B), height: 1.5),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
