// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../data/unit_dashboard_api.dart';
import '../../models/unit_dashboard.dart';

class UnitDashboardScreen extends StatefulWidget {
  const UnitDashboardScreen({
    required this.repository,
    required this.userName,
    required this.onLogout,
    super.key,
  });

  final UnitDashboardRepository repository;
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
        title: const Text(
          'Dashboard Operator',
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
            userName: widget.userName,
          );
        },
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.dashboard,
    required this.userName,
  });

  final UnitDashboard dashboard;
  final String userName;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'Halo, $userName',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          dashboard.unitName,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF64748B),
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
          childAspectRatio: 1.8,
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
        Text(
          'Progres Verifikasi',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tahapan terbaru untuk pengajuan di unit Anda.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF64748B),
              ),
        ),
        const SizedBox(height: 12),
        if (dashboard.latestSubmissions.isEmpty)
          const _EmptyState()
        else
          ...dashboard.latestSubmissions.map(
            (submission) => _SubmissionCard(submission: submission),
          ),
      ],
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

class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({required this.submission});

  final VerificationSubmission submission;

  static const _stages = [
    ('operator', 'Operator / Pengusul'),
    ('pimpinan_unit', 'Pimpinan Unit'),
    ('tim_sakip', 'Tim SAKIP'),
    ('spi', 'Audit Internal / SPI'),
    ('kpa', 'KPA / Direktur'),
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
                label: _stages[index].$2,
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
    required this.label,
    required this.isLast,
    required this.isDone,
    required this.isCurrent,
    required this.currentMessage,
  });

  final String label;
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

    return SizedBox(
      height: isLast ? 30 : 42,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone || isCurrent ? color : Colors.white,
                    border: Border.all(color: color, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: isDone
                      ? const Icon(Icons.check, size: 13, color: Colors.white)
                      : isCurrent
                          ? const Icon(
                              Icons.more_horiz,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: const Color(0xFFE2E8F0)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isCurrent || isDone
                            ? const Color(0xFF1E293B)
                            : const Color(0xFF94A3B8),
                        fontWeight:
                            isCurrent ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (isCurrent)
                    Flexible(
                      child: Text(
                        currentMessage,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: currentMessage.startsWith('Perlu') ||
                                  currentMessage.startsWith('Revisi')
                              ? const Color(0xFFB45309)
                              : const Color(0xFF2563EB),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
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
