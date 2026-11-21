// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usul_anggaran/features/dashboard/data/unit_dashboard_api.dart';
import 'package:usul_anggaran/features/dashboard/models/unit_dashboard.dart';
import 'package:usul_anggaran/features/dashboard/presentation/screens/unit_dashboard_screen.dart';

class _FakeUnitDashboardRepository implements UnitDashboardRepository {
  @override
  Future<UnitDashboard> getDashboard() async => const UnitDashboard(
        unitName: 'Jurusan Informatika',
        submissionCount: 1,
        pendingCount: 1,
        revisionCount: 0,
        approvedCount: 0,
        latestSubmissions: [
          VerificationSubmission(
            id: 8,
            number: 'USL/2026/12/0008',
            totalAmount: '1500000',
            status: 'pending',
            currentPosition: 'tim_sakip',
          ),
        ],
      );
}

void main() {
  testWidgets('menampilkan ringkasan dan tahap verifikasi aktif',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: UnitDashboardScreen(
          repository: _FakeUnitDashboardRepository(),
          userName: 'Operator Unit',
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jurusan Informatika'), findsOneWidget);
    expect(find.text('Ringkasan Pengajuan'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();

    expect(find.text('Progres Verifikasi'), findsOneWidget);
    expect(find.text('USL/2026/12/0008'), findsOneWidget);
    expect(find.text('Tim SAKIP'), findsOneWidget);
    expect(find.text('Sedang diperiksa'), findsOneWidget);
    expect(find.text('Rp 1.500.000'), findsOneWidget);
  });
}
