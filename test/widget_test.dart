// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usul_anggaran/features/guidebook/data/guidebook_api.dart';
import 'package:usul_anggaran/features/guidebook/models/guidebook.dart';
import 'package:usul_anggaran/features/guidebook/presentation/screens/guidebook_screen.dart';

class _FakeGuidebookRepository implements GuidebookRepository {
  _FakeGuidebookRepository(this.guidebooks);

  final List<Guidebook> guidebooks;

  @override
  Future<List<Guidebook>> getGuidebooks() async => guidebooks;

  @override
  Future<Guidebook> getGuidebook(int id) async =>
      guidebooks.firstWhere((guidebook) => guidebook.id == id);

  @override
  Uri imageUri(String imagePath) =>
      Uri.parse('https://api.example.com$imagePath');
}

void main() {
  testWidgets('menampilkan panduan dan membuka detail artikel', (tester) async {
    final repository = _FakeGuidebookRepository([
      const Guidebook(
        id: 1,
        judul: 'Cara mengajukan anggaran',
        konten: 'Panduan langkah demi langkah untuk mengajukan anggaran.',
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: GuidebookScreen(repository: repository, userRole: 'operator'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Panduan Operator'), findsOneWidget);
    expect(find.text('Cara mengajukan anggaran'), findsOneWidget);
    await tester.tap(find.text('Cara mengajukan anggaran'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Panduan'), findsOneWidget);
    expect(
      find.text('Panduan langkah demi langkah untuk mengajukan anggaran.'),
      findsOneWidget,
    );
  });

  testWidgets('menampilkan empty state saat belum ada panduan', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GuidebookScreen(
          repository: _FakeGuidebookRepository([]),
          userRole: 'operator',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada panduan'), findsOneWidget);
  });

  testWidgets('meminta konfirmasi sebelum logout', (tester) async {
    var logoutCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: GuidebookScreen(
          repository: _FakeGuidebookRepository([]),
          userRole: 'operator',
          onLogout: () async {
            logoutCount++;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari akun?'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(logoutCount, 0);

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();
    expect(logoutCount, 1);
  });

  testWidgets('mencari panduan berdasarkan judul', (tester) async {
    final repository = _FakeGuidebookRepository([
      const Guidebook(
          id: 1, judul: 'Panduan operator', konten: 'Langkah operator.'),
      const Guidebook(
          id: 2, judul: 'Panduan verifikasi', konten: 'Langkah verifikator.'),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: GuidebookScreen(repository: repository, userRole: 'operator'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'verifikasi');
    await tester.pumpAndSettle();

    expect(find.text('Panduan verifikasi'), findsOneWidget);
    expect(find.text('Panduan operator'), findsNothing);
  });

  testWidgets('superadmin melihat label kategori di setiap panduan',
      (tester) async {
    final repository = _FakeGuidebookRepository([
      const Guidebook(
        id: 1,
        judul: 'Panduan operator',
        kategori: 'operator',
      ),
      const Guidebook(
        id: 2,
        judul: 'Panduan SPI',
        kategori: 'spi',
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: GuidebookScreen(
          repository: repository,
          userRole: 'superadmin',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Semua panduan'), findsOneWidget);
    expect(find.text('Operator'), findsOneWidget);
    expect(find.text('SPI'), findsOneWidget);
  });
}
