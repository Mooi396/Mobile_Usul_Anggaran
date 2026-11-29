// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../guidebook/data/guidebook_api.dart';
import '../../../guidebook/models/guidebook.dart';
import '../../data/unit_dashboard_api.dart';
import '../../models/unit_dashboard.dart';

class UnitDashboardScreen extends StatefulWidget {
  const UnitDashboardScreen({
    required this.repository,
    required this.guidebookRepository,
    required this.userName,
    required this.onLogout,
    super.key,
  });

  final UnitDashboardRepository repository;
  final GuidebookRepository guidebookRepository;
  final String userName;
  final Future<void> Function() onLogout;

  @override
  State<UnitDashboardScreen> createState() => _UnitDashboardScreenState();
}

class _UnitDashboardScreenState extends State<UnitDashboardScreen> {
  late Future<UnitDashboard> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = widget.repository.getDashboard();
  }

  void _reload() {
    setState(() {
      _dashboardFuture = widget.repository.getDashboard();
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
    if (shouldLogout == true) await widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'POLINDRA',
              style: TextStyle(
                color: Color(0xFF1458D4),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              'Guide Book',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<UnitDashboard>(
        future: _dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorState(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }

          final dashboard = snapshot.data;
          if (dashboard == null) {
            return const _ErrorState(
              message: 'Data dashboard tidak tersedia.',
            );
          }
          return _DashboardContent(
            dashboard: dashboard,
            guidebookRepository: widget.guidebookRepository,
            userName: widget.userName,
          );
        },
      ),
    );
  }
}

class _DashboardContent extends StatefulWidget {
  const _DashboardContent({
    required this.dashboard,
    required this.guidebookRepository,
    required this.userName,
  });

  final UnitDashboard dashboard;
  final GuidebookRepository guidebookRepository;
  final String userName;

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = widget.dashboard;
    final query = _query.toLowerCase();
    final submissions = dashboard.latestSubmissions
        .where(
          (submission) =>
              submission.number.toLowerCase().contains(query) ||
              submission.status.toLowerCase().contains(query),
        )
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        const Text(
          'DOKUMENTASI RESMI',
          style: TextStyle(
            color: Color(0xFF1458D4),
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                'Guide Book & Panduan',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF172B4D),
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFE0E7FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                child: Text(
                  'OPERATOR',
                  style: TextStyle(
                    color: Color(0xFF1E40AF),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _OperatorHero(
          userName: widget.userName,
          unitName: dashboard.unitName,
          submissionCount: dashboard.submissionCount,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value.trim()),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Cari nomor pengajuan atau status verifikasi',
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
        const SizedBox(height: 20),
        Text(
          'Ringkasan Pengajuan',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _SummaryCard(
              title: 'Total Pengajuan',
              count: dashboard.submissionCount,
              color: const Color(0xFF2563EB),
              icon: Icons.description_outlined,
            ),
            _SummaryCard(
              title: 'Dalam Verifikasi',
              count: dashboard.pendingCount,
              color: const Color(0xFFD97706),
              icon: Icons.hourglass_top_rounded,
            ),
            _SummaryCard(
              title: 'Perlu Revisi',
              count: dashboard.revisionCount,
              color: const Color(0xFFDC2626),
              icon: Icons.edit_note_rounded,
            ),
            _SummaryCard(
              title: 'Disetujui',
              count: dashboard.approvedCount,
              color: const Color(0xFF059669),
              icon: Icons.check_circle_outline_rounded,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Icon(
              Icons.account_tree_outlined,
              color: Color(0xFF1458D4),
              size: 23,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Alur Verifikasi Anggaran',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Text(
                  'BAB 5 SOP',
                  style: TextStyle(
                    color: Color(0xFF1458D4),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'Setiap usulan melewati pemeriksaan bertahap sebelum finalisasi anggaran.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF64748B),
                height: 1.4,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          'Progres Verifikasi',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tahapan untuk pengajuan terbaru di ${dashboard.unitName}.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF64748B),
              ),
        ),
        const SizedBox(height: 12),
        if (dashboard.latestSubmissions.isEmpty)
          const _EmptyState()
        else if (submissions.isEmpty)
          _EmptySearchState(
            onClear: () {
              _searchController.clear();
              setState(() => _query = '');
            },
          )
        else
          ...submissions.map(
            (submission) => _SubmissionCard(submission: submission),
          ),
        const SizedBox(height: 12),
        _GuideModules(
          repository: widget.guidebookRepository,
          userRole: 'operator',
        ),
        const SizedBox(height: 14),
        _OperatorHelpCard(unitName: dashboard.unitName),
        const SizedBox(height: 22),
        const Center(
          child: Text(
            '© 2025 Bagian Perencanaan & Keuangan Politeknik Negeri Indramayu',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _OperatorHero extends StatelessWidget {
  const _OperatorHero({
    required this.userName,
    required this.unitName,
    required this.submissionCount,
  });

  final String userName;
  final String unitName;
  final int submissionCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF064CCB), Color(0xFF3672EE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x332563EB),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -54,
            bottom: -78,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                color: Color(0x22FFFFFF),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0x33FFFFFF),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'SOP MODUL MOBILE POLINDRA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: Colors.white,
                        size: 14,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Bab 4.2',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Panduan Operasional Verifikator Mobile',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
              ),
              const SizedBox(height: 9),
              Text(
                'Selamat datang, $userName. Kelola usulan $unitName dan pantau $submissionCount pengajuan terbaru.',
                style: const TextStyle(
                  color: Color(0xFFE6EEFF),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Akuntabel  •  Transparan  •  Tepat Waktu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.menu_book_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  final String title;
  final int count;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 22),
            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF475569),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideModules extends StatefulWidget {
  const _GuideModules({
    required this.repository,
    required this.userRole,
  });

  final GuidebookRepository repository;
  final String userRole;

  @override
  State<_GuideModules> createState() => _GuideModulesState();
}

class _GuideModulesState extends State<_GuideModules> {
  late Future<List<Guidebook>> _guidebooksFuture;

  @override
  void initState() {
    super.initState();
    _guidebooksFuture = widget.repository.getGuidebooks();
  }

  void _reload() {
    setState(() {
      _guidebooksFuture = widget.repository.getGuidebooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder<List<Guidebook>>(
          future: _guidebooksFuture,
          builder: (context, snapshot) {
            final guidebooks = snapshot.data ?? const <Guidebook>[];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.library_books_outlined,
                      color: Color(0xFF1458D4),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Modul Petunjuk Penggunaan',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ),
                    Text(
                      snapshot.connectionState == ConnectionState.waiting
                          ? 'MEMUAT'
                          : '${guidebooks.length} PANDUAN',
                      style: const TextStyle(
                        color: Color(0xFF1458D4),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (snapshot.hasError)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Daftar panduan belum dapat dimuat.',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            snapshot.error.toString(),
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              height: 1.4,
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _reload,
                              child: const Text('Coba lagi'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (guidebooks.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Belum ada panduan untuk kategori ${_guidebookCategory(widget.userRole)}.',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                    ),
                  )
                else
                  ...guidebooks.map(
                    (guidebook) => _GuidebookModuleCard(
                      guidebook: guidebook,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _GuidebookModuleCard extends StatelessWidget {
  const _GuidebookModuleCard({required this.guidebook});

  final Guidebook guidebook;

  @override
  Widget build(BuildContext context) {
    final summary = guidebook.konten.trim();
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(68, 0, 16, 16),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.menu_book_outlined,
            color: Color(0xFF1458D4),
          ),
        ),
        title: Text(
          guidebook.judul,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF172B4D),
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          summary.isEmpty ? 'Buka untuk melihat panduan' : summary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF64748B)),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              summary.isEmpty ? 'Konten panduan belum tersedia.' : summary,
              style: const TextStyle(
                color: Color(0xFF475569),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _guidebookCategory(String role) {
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
    default:
      return role;
  }
}

class _OperatorHelpCard extends StatelessWidget {
  const _OperatorHelpCard({required this.unitName});

  final String unitName;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.help_outline_rounded,
                  color: Color(0xFF1458D4),
                ),
                const SizedBox(width: 9),
                Text(
                  'Pusat Bantuan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Butuh bantuan teknis atau konsultasi usulan? Hubungi administrator atau pengelola anggaran $unitName.',
              style: const TextStyle(
                color: Color(0xFF475569),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(
              Icons.search_off_rounded,
              color: Color(0xFF2563EB),
              size: 36,
            ),
            const SizedBox(height: 10),
            const Text(
              'Pengajuan tidak ditemukan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 5),
            const Text(
              'Coba kata kunci yang berbeda.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onClear,
              child: const Text('Hapus pencarian'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({required this.submission});

  final VerificationSubmission submission;

  static const _stages = [
    (
      'operator',
      'Operator & Pengusul',
      'Entri rincian belanja, volume, dan pembagian pagu unit.',
      'Input Web'
    ),
    (
      'pimpinan_unit',
      'Verifikator 1: Unit / Jurusan',
      'Kesesuaian volume kegiatan, urgensi, dan ketercapaian IKU.',
      'Unit'
    ),
    (
      'tim_sakip',
      'Verifikator 2: BAPAKSI / SAKIP',
      'Penetapan standar akun dan keselarasan rencana kerja.',
      'Sinkronisasi'
    ),
    (
      'spi',
      'Audit Internal: SPI POLINDRA',
      'Uji kepatuhan SBM dan kelengkapan administrasi.',
      'Kepatuhan'
    ),
    (
      'kpa',
      'KPA / Direktur POLINDRA',
      'Persetujuan akhir dan finalisasi alokasi anggaran.',
      'Finalisasi'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = _stages.indexWhere(
      (stage) => stage.$1 == submission.currentPosition,
    );
    final activeIndex = currentIndex < 0 ? 0 : currentIndex;
    final approved = submission.status == 'approved';
    final rejected = submission.status == 'rejected';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    submission.number,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: const Color(0xFF1E293B),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                _StatusBadge(status: submission.status),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              _formatRupiah(submission.totalAmount),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF64748B),
                  ),
            ),
            const SizedBox(height: 16),
            for (var index = 0; index < _stages.length; index++)
              _StageRow(
                number: index + 1,
                label: _stages[index].$2,
                description: _stages[index].$3,
                tag: _stages[index].$4,
                isLast: index == _stages.length - 1,
                isDone: approved || (!rejected && index < activeIndex),
                isCurrent: !approved && !rejected && index == activeIndex,
                currentMessage: _currentStageMessage(submission),
              ),
            if (rejected)
              const Text(
                'Pengajuan ditolak.',
                style: TextStyle(
                  color: Color(0xFFB91C1C),
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.number,
    required this.label,
    required this.description,
    required this.tag,
    required this.isLast,
    required this.isDone,
    required this.isCurrent,
    required this.currentMessage,
  });

  final int number;
  final String label;
  final String description;
  final String tag;
  final bool isLast;
  final bool isDone;
  final bool isCurrent;
  final String currentMessage;

  @override
  Widget build(BuildContext context) {
    final color = isDone
        ? const Color(0xFF059669)
        : isCurrent
            ? const Color(0xFF2563EB)
            : const Color(0xFFCBD5E1);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone || isCurrent ? color : Colors.white,
                    border: Border.all(color: color, width: 1.5),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 15, color: Colors.white)
                      : Text(
                          '$number',
                          style: TextStyle(
                            color: isCurrent ? Colors.white : color,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: const Color(0xFFD8E5FF),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF3FF),
                borderRadius: BorderRadius.circular(12),
                border: isCurrent
                    ? Border.all(color: const Color(0xFFB9CCFF))
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            color: const Color(0xFF172B4D),
                            fontWeight:
                                isCurrent ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      _StageTag(
                        label: isCurrent ? currentMessage : tag,
                        isCurrent: isCurrent,
                        isDone: isDone,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageTag extends StatelessWidget {
  const _StageTag({
    required this.label,
    required this.isCurrent,
    required this.isDone,
  });

  final String label;
  final bool isCurrent;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final color = isCurrent
        ? const Color(0xFF1458D4)
        : isDone
            ? const Color(0xFF047857)
            : const Color(0xFF475569);
    final background = isCurrent
        ? const Color(0xFFFFF1C2)
        : isDone
            ? const Color(0xFFD1FAE5)
            : Colors.white;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 92),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color, background) = switch (status) {
      'approved' => (
          'Disetujui',
          const Color(0xFF047857),
          const Color(0xFFD1FAE5)
        ),
      'revision' => (
          'Perlu Revisi',
          const Color(0xFFB45309),
          const Color(0xFFFEF3C7)
        ),
      'rejected' => (
          'Ditolak',
          const Color(0xFFB91C1C),
          const Color(0xFFFEE2E2)
        ),
      'draft' => ('Draf', const Color(0xFF475569), const Color(0xFFF1F5F9)),
      _ => ('Berlangsung', const Color(0xFF1D4ED8), const Color(0xFFDBEAFE)),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 36,
              color: Color(0xFF64748B),
            ),
            const SizedBox(height: 10),
            Text(
              'Belum ada pengajuan',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Progres verifikasi akan muncul setelah pengajuan dibuat.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42, color: Color(0xFFDC2626)),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
            ],
          ],
        ),
      ),
    );
  }
}

String _currentStageMessage(VerificationSubmission submission) {
  if (submission.status == 'revision') {
    return submission.currentPosition == 'operator'
        ? 'Perlu perbaikan'
        : 'Revisi dikembalikan';
  }
  if (submission.status == 'draft') return 'Belum diajukan';
  return 'Sedang diperiksa';
}

String _formatRupiah(String value) {
  final grouped = value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp $grouped';
}
