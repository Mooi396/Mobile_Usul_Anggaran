// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usul_anggaran/features/guidebook/data/guidebook_api.dart';
import 'package:usul_anggaran/features/guidebook/models/guidebook.dart';
import 'package:usul_anggaran/features/verification/data/verification_api.dart';
import 'package:usul_anggaran/features/verification/presentation/screens/verifier_home_screen.dart';
import 'package:usul_anggaran/features/verification/presentation/screens/verification_home_screen.dart';

class _FakeVerificationRepository implements VerificationRepository {
  var decisions = 0;

  @override
  Future<String> decide(
    int id, {
    required String action,
    String? note,
  }) async {
    decisions++;
    return 'Pengajuan diteruskan.';
  }

  @override
  Future<VerificationSubmissionDetail> getSubmission(int id) async =>
      const VerificationSubmissionDetail(
        id: 8,
        number: 'USL/2026/12/0008',
        totalAmount: '1500000',
        status: 'pending',
        currentPosition: 'tim_sakip',
        unitName: 'Jurusan Informatika',
        revisionNote: null,
        items: [
          VerificationBudgetItem(
            name: 'Pengadaan bahan',
            volume: '3',
            unit: 'Unit',
            totalAmount: '1500000',
          ),
        ],
      );

  @override
  Future<List<VerificationSubmission>> getSubmissions() async => const [
        VerificationSubmission(
          id: 8,
          number: 'USL/2026/12/0008',
          totalAmount: '1500000',
          status: 'pending',
          currentPosition: 'tim_sakip',
          unitName: 'Jurusan Informatika',
        ),
      ];
}

class _FakeGuidebookRepository implements GuidebookRepository {
  _FakeGuidebookRepository([this.guidebooks = const []]);

  final List<Guidebook> guidebooks;

  @override
  Future<List<Guidebook>> getGuidebooks() async => guidebooks;

  @override
  Future<Guidebook> getGuidebook(int id) async =>
      guidebooks.firstWhere((guidebook) => guidebook.id == id);

  @override
  Uri imageUri(String imagePath) => Uri.parse(imagePath);
}

void main() {
  testWidgets(
      'menyembunyikan progres dari verifikator dan mengirim persetujuan',
      (tester) async {
    final repository = _FakeVerificationRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: VerificationHomeScreen(
          repository: repository,
          guidebookRepository: _FakeGuidebookRepository(),
          userName: 'Petugas SAKIP',
          userRole: 'tim_sakip',
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Verifikasi Pengajuan'), findsOneWidget);
    expect(find.text('Pemeriksaan Usulan Anggaran'), findsOneWidget);
    expect(find.text('Perlu tinjauan Anda'), findsOneWidget);
    expect(find.textContaining('Tahap:'), findsNothing);
    await tester.tap(find.text('USL/2026/12/0008'));
    await tester.pumpAndSettle();

    expect(find.text('Pengadaan bahan'), findsOneWidget);
    expect(find.text('Alur Verifikasi'), findsNothing);
    expect(find.text('Pimpinan Unit'), findsNothing);
    expect(find.text('Tim SAKIP'), findsNothing);
    expect(find.text('Satuan Pengawasan Internal (SPI)'), findsNothing);
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Setujui'));
    await tester.tap(find.text('Setujui').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Setujui').last);
    await tester.pumpAndSettle();

    expect(repository.decisions, 1);
  });

  testWidgets('tab guide book verifikator memakai kategori role-nya',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: VerifierHomeScreen(
          verificationRepository: _FakeVerificationRepository(),
          guidebookRepository: _FakeGuidebookRepository(),
          userName: 'Petugas SPI',
          userRole: 'spi',
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guide Book'));
    await tester.pumpAndSettle();

    expect(find.text('Panduan SPI'), findsOneWidget);
    expect(find.text('Belum ada panduan untuk kategori SPI.'), findsOneWidget);
  });

  testWidgets('dashboard SAKIP dan SPI menampilkan panduan seperti Operator',
      (tester) async {
    for (final role in ['tim_sakip', 'spi']) {
      final categoryName = role == 'spi' ? 'SPI' : 'Tim SAKIP';
      final guidebookRepository = _FakeGuidebookRepository([
        Guidebook(
          id: 1,
          judul: 'Panduan $categoryName',
          konten: 'Panduan pemeriksaan untuk $categoryName.',
          kategori: role,
        ),
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: VerificationHomeScreen(
            repository: _FakeVerificationRepository(),
            guidebookRepository: guidebookRepository,
            userName: 'Petugas $categoryName',
            userRole: role,
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Modul Petunjuk Penggunaan'), findsOneWidget);
      expect(find.text('1 PANDUAN'), findsOneWidget);
      for (var attempt = 0;
          attempt < 6 && find.text('Panduan $categoryName').evaluate().isEmpty;
          attempt++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -250));
        await tester.pumpAndSettle();
      }
      expect(find.text('Panduan $categoryName'), findsOneWidget);
    }
  });
}
