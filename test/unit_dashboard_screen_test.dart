// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usul_anggaran/features/dashboard/data/unit_dashboard_api.dart';
import 'package:usul_anggaran/features/dashboard/models/unit_dashboard.dart';
import 'package:usul_anggaran/features/dashboard/presentation/screens/unit_dashboard_screen.dart';
import 'package:usul_anggaran/features/guidebook/data/guidebook_api.dart';
import 'package:usul_anggaran/features/guidebook/models/guidebook.dart';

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

class _FakeGuidebookRepository implements GuidebookRepository {
  @override
  Future<List<Guidebook>> getGuidebooks() async => const [
        Guidebook(
          id: 1,
          judul: 'Panduan Pengajuan Anggaran',
          konten: 'Langkah pengajuan anggaran untuk operator unit.',
          kategori: 'operator',
        ),
      ];

  @override
  Future<Guidebook> getGuidebook(int id) async =>
      (await getGuidebooks()).single;

  @override
  Uri imageUri(String imagePath) => Uri.parse(imagePath);
}

void main() {
  testWidgets('dashboard operator tetap muat pada layar ponsel',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: UnitDashboardScreen(
          repository: _FakeUnitDashboardRepository(),
          guidebookRepository: _FakeGuidebookRepository(),
          userName: 'Operator Unit',
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.textContaining('BAPAKSI / SAKIP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menampilkan ringkasan dan tahap verifikasi aktif',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: UnitDashboardScreen(
          repository: _FakeUnitDashboardRepository(),
          guidebookRepository: _FakeGuidebookRepository(),
          userName: 'Operator Unit',
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Jurusan Informatika'), findsOneWidget);
    expect(find.text('Ringkasan Pengajuan'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();

    expect(find.text('Progres Verifikasi'), findsOneWidget);
    expect(find.text('USL/2026/12/0008'), findsOneWidget);
    expect(find.textContaining('SAKIP'), findsOneWidget);
    expect(find.text('Sedang diperiksa'), findsOneWidget);
    expect(find.text('Rp 1.500.000'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -1800));
    await tester.pumpAndSettle();
    expect(find.text('Panduan Pengajuan Anggaran'), findsOneWidget);
    await tester.tap(find.text('Panduan Pengajuan Anggaran'));
    await tester.pumpAndSettle();
    expect(
      find.text('Langkah pengajuan anggaran untuk operator unit.'),
      findsNWidgets(2),
    );
  });
}
