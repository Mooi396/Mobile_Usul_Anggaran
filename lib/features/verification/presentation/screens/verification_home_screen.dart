// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../guidebook/data/guidebook_api.dart';
import '../../../guidebook/presentation/widgets/guidebook_modules.dart';
import '../../data/verification_api.dart';

class VerificationHomeScreen extends StatefulWidget {
  const VerificationHomeScreen({
    required this.repository,
    required this.guidebookRepository,
    required this.userName,
    required this.userRole,
    required this.onLogout,
    super.key,
  });

  final VerificationRepository repository;
  final GuidebookRepository guidebookRepository;
  final String userName;
  final String userRole;
  final Future<void> Function() onLogout;

  @override
  State<VerificationHomeScreen> createState() => _VerificationHomeScreenState();
}

class _VerificationHomeScreenState extends State<VerificationHomeScreen> {
  final _searchController = TextEditingController();
  late Future<List<VerificationSubmission>> _submissionsFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _submissionsFuture = widget.repository.getSubmissions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _submissionsFuture = widget.repository.getSubmissions();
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

  Future<void> _openSubmission(VerificationSubmission submission) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => VerificationDetailScreen(
          repository: widget.repository,
          submissionId: submission.id,
          userRole: widget.userRole,
        ),
      ),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Verifikasi Pengajuan',
          style: TextStyle(fontWeight: FontWeight.w700),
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
      body: FutureBuilder<List<VerificationSubmission>>(
        future: _submissionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _EmptyOrErrorState(
              icon: Icons.wifi_off_rounded,
              title: 'Pengajuan belum dapat dimuat',
              message: snapshot.error.toString(),
              actionLabel: 'Coba lagi',
              onAction: _reload,
            );
          }

          final submissions = snapshot.data ?? const <VerificationSubmission>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              _VerificationHero(
                userName: widget.userName,
                role: widget.userRole,
              ),
              if (const {'tim_sakip', 'spi'}.contains(widget.userRole)) ...[
                const SizedBox(height: 18),
                GuidebookModules(
                  repository: widget.guidebookRepository,
                  userRole: widget.userRole,
                ),
              ],
              const SizedBox(height: 18),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value.trim()),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari nomor usulan atau unit kerja',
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
              const SizedBox(height: 22),
              Row(
                children: [
                  const Icon(
                    Icons.fact_check_outlined,
                    color: Color(0xFF2563EB),
                    size: 23,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Daftar Pengajuan',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Text(
                    '${submissions.length} usulan',
                    style: const TextStyle(
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (submissions.isEmpty)
                const _EmptyOrErrorState(
                  icon: Icons.inbox_outlined,
                  title: 'Belum ada pengajuan',
                  message: 'Pengajuan yang perlu ditinjau akan muncul di sini.',
                )
              else if (_filteredSubmissions(submissions).isEmpty)
                _EmptyOrErrorState(
                  icon: Icons.search_off_rounded,
                  title: 'Pengajuan tidak ditemukan',
                  message: 'Coba kata kunci nomor usulan atau unit lain.',
                  actionLabel: 'Hapus pencarian',
                  onAction: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                )
              else
                ..._filteredSubmissions(submissions).map(
                  (submission) => _SubmissionCard(
                    submission: submission,
                    userRole: widget.userRole,
                    onTap: () => _openSubmission(submission),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  List<VerificationSubmission> _filteredSubmissions(
    List<VerificationSubmission> submissions,
  ) {
    if (_query.isEmpty) return submissions;
    final query = _query.toLowerCase();
    return submissions
        .where(
          (submission) =>
              submission.number.toLowerCase().contains(query) ||
              (submission.unitName?.toLowerCase().contains(query) ?? false),
        )
        .toList(growable: false);
  }
}

class _VerificationHero extends StatelessWidget {
  const _VerificationHero({required this.userName, required this.role});

  final String userName;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF064CCB), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x332563EB),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -54,
            bottom: -74,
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
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0x33FFFFFF),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  child: Text(
                    'RUANG VERIFIKASI  •  ${_roleName(role).toUpperCase()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Pemeriksaan Usulan Anggaran',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
              ),
              const SizedBox(height: 9),
              Text(
                'Halo, $userName. Tinjau rincian usulan dan berikan keputusan sesuai kewenangan Anda.',
                style: const TextStyle(
                  color: Color(0xFFE6EEFF),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 17,
                    color: Colors.white,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Akuntabel  •  Transparan  •  Tepat Waktu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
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

class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({
    required this.submission,
    required this.userRole,
    required this.onTap,
  });

  final VerificationSubmission submission;
  final String userRole;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final canReview = submission.currentPosition == userRole &&
        (submission.status == 'pending' || submission.status == 'revision');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: Color(0xFF1458D4),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            submission.number,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: const Color(0xFF172B4D),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        _StatusBadge(status: submission.status),
                      ],
                    ),
                    if (submission.unitName != null) ...[
                      const SizedBox(height: 5),
                      Text(
                        submission.unitName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF64748B)),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      _formatRupiah(submission.totalAmount),
                      style: const TextStyle(
                        color: Color(0xFF172B4D),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            canReview
                                ? 'Perlu tinjauan Anda'
                                : 'Buka rincian pengajuan',
                            style: TextStyle(
                              color: canReview
                                  ? const Color(0xFF1458D4)
                                  : const Color(0xFF64748B),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFF64748B),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VerificationDetailScreen extends StatefulWidget {
  const VerificationDetailScreen({
    required this.repository,
    required this.submissionId,
    required this.userRole,
    super.key,
  });

  final VerificationRepository repository;
  final int submissionId;
  final String userRole;

  @override
  State<VerificationDetailScreen> createState() =>
      _VerificationDetailScreenState();
}

class _VerificationDetailScreenState extends State<VerificationDetailScreen> {
  late Future<VerificationSubmissionDetail> _detailFuture;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _detailFuture = widget.repository.getSubmission(widget.submissionId);
  }

  void _reload() {
    setState(() {
      _detailFuture = widget.repository.getSubmission(widget.submissionId);
    });
  }

  Future<void> _approve() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Setujui pengajuan?'),
        content: const Text(
          'Pengajuan akan diteruskan ke tahap verifikasi berikutnya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _decide(action: 'approve');
  }

  Future<void> _requestRevision() async {
    final noteController = TextEditingController();
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kembalikan pengajuan'),
        content: TextField(
          controller: noteController,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          maxLength: 5000,
          decoration: const InputDecoration(
            labelText: 'Catatan perbaikan',
            hintText: 'Jelaskan bagian yang perlu diperbaiki',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final value = noteController.text.trim();
              if (value.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Catatan perbaikan wajib diisi.'),
                  ),
                );
                return;
              }
              Navigator.of(context).pop(value);
            },
            child: const Text('Kirim catatan'),
          ),
        ],
      ),
    );
    noteController.dispose();
    if (note == null) return;
    if (note.trim().isEmpty) {
      _showMessage('Catatan perbaikan wajib diisi.');
      return;
    }
    await _decide(action: 'revise', note: note);
  }

  Future<void> _decide({required String action, String? note}) async {
    setState(() => _isSubmitting = true);
    try {
      final message = await widget.repository.decide(
        widget.submissionId,
        action: action,
        note: note,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      Navigator.of(context).pop(true);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showMessage(error.toString());
      _reload();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Pengajuan',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<VerificationSubmissionDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _EmptyOrErrorState(
              icon: Icons.error_outline_rounded,
              title: 'Detail belum dapat dimuat',
              message: snapshot.error.toString(),
              actionLabel: 'Coba lagi',
              onAction: _reload,
            );
          }
          final detail = snapshot.data;
          if (detail == null) {
            return const _EmptyOrErrorState(
              icon: Icons.error_outline_rounded,
              title: 'Detail tidak tersedia',
              message: 'Muat ulang untuk mencoba kembali.',
            );
          }
          return _buildDetail(detail);
        },
      ),
    );
  }

  Widget _buildDetail(VerificationSubmissionDetail detail) {
    final canReview = detail.currentPosition == widget.userRole &&
        (detail.status == 'pending' || detail.status == 'revision');
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        detail.number,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ),
                    _StatusBadge(status: detail.status),
                  ],
                ),
                if (detail.unitName != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    detail.unitName!,
                    style: const TextStyle(color: Color(0xFF64748B)),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Total pengajuan',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatRupiah(detail.totalAmount),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF1E293B),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ),
        if (detail.revisionNote != null && detail.revisionNote!.isNotEmpty) ...[
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Catatan revisi terakhir',
                    style: TextStyle(
                      color: Color(0xFFB45309),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(detail.revisionNote!),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        Text(
          'Rincian Anggaran',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        if (detail.items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Tidak ada rincian pengajuan.'),
            ),
          )
        else
          ...detail.items.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Volume: ${item.volume}${item.unit == null ? '' : ' ${item.unit}'}',
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatRupiah(item.totalAmount),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (canReview) ...[
          const SizedBox(height: 10),
          if (_isSubmitting)
            const Center(child: CircularProgressIndicator())
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _requestRevision,
                    icon: const Icon(Icons.reply_rounded),
                    label: const Text('Kembalikan'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _approve,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Setujui'),
                  ),
                ),
              ],
            ),
        ] else ...[
          const SizedBox(height: 8),
          const Card(
            color: Color(0xFFEFF6FF),
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Pengajuan ini tidak menunggu keputusan dari akun Anda saat ini.',
                style: TextStyle(color: Color(0xFF1D4ED8), height: 1.4),
              ),
            ),
          ),
        ],
      ],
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

class _EmptyOrErrorState extends StatelessWidget {
  const _EmptyOrErrorState({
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
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: const Color(0xFF2563EB)),
            const SizedBox(height: 14),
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
              const SizedBox(height: 18),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

String _roleName(String role) {
  switch (role) {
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

String _formatRupiah(String value) {
  final grouped = value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp $grouped';
}
