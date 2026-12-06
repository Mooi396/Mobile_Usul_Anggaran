import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:usul_anggaran/features/guidebook/data/guidebook_api.dart';

void main() {
  test('memuat daftar panduan dari endpoint backend', () async {
    final api = GuidebookApi(
      baseUrl: 'http://localhost:5000',
      accessTokenProvider: () async => 'mobile-token',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/guidebooks');
        expect(request.headers['authorization'], 'Bearer mobile-token');
        return http.Response(
          jsonEncode([
            {
              'id': 12,
              'judul': 'Panduan pengajuan',
              'gambar': ['/uploads/guidebook/panduan.png'],
              'kategori': 'operator',
            },
          ]),
          200,
        );
      }),
    );

    final guidebooks = await api.getGuidebooks();

    expect(guidebooks, hasLength(1));
    expect(guidebooks.single.id, 12);
    expect(guidebooks.single.judul, 'Panduan pengajuan');
    expect(guidebooks.single.gambar, '/uploads/guidebook/panduan.png');
    expect(guidebooks.single.kategori, 'operator');
    expect(
      api.imageUri(guidebooks.single.gambar!).toString(),
      'http://localhost:5000/uploads/guidebook/panduan.png',
    );
  });

  test('memuat detail panduan berdasarkan id', () async {
    final api = GuidebookApi(
      baseUrl: 'http://localhost:5000/',
      accessTokenProvider: () async => 'mobile-token',
      client: MockClient((request) async {
        expect(request.url.path, '/guidebooks/12');
        expect(request.headers['authorization'], 'Bearer mobile-token');
        return http.Response(
          jsonEncode({
            'id': 12,
            'judul': 'Panduan pengajuan',
            'gambar': ['/uploads/guidebook/detail.png'],
            'kategori': 'operator',
          }),
          200,
        );
      }),
    );

    final guidebook = await api.getGuidebook(12);

    expect(guidebook.id, 12);
    expect(guidebook.konten, isEmpty);
    expect(guidebook.gambar, '/uploads/guidebook/detail.png');
    expect(guidebook.kategori, 'operator');
  });

  test('memetakan respons guidebook backend yang menggunakan sections',
      () async {
    final api = GuidebookApi(
      baseUrl: 'http://localhost:5000',
      accessTokenProvider: () async => 'mobile-token',
      client: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'id': 12,
            'judul': 'Panduan pengajuan',
            'image': 'main-panduan.png',
            'url': 'http://localhost:5000/storage/guidebook/main-panduan.png',
            'role': 'operator',
            'kesimpulan': 'Gunakan data yang valid.',
            'sections': [
              {
                'urutan': 1,
                'subjudul': 'Langkah awal',
                'konten': 'Buka menu pengajuan.',
                'image': 'sec-panduan.png',
              },
            ],
          }),
          200,
        );
      }),
    );

    final guidebook = await api.getGuidebook(12);

    expect(guidebook.konten, 'Langkah awal\nBuka menu pengajuan.');
    expect(guidebook.gambar,
        'http://localhost:5000/storage/guidebook/main-panduan.png');
    expect(guidebook.kategori, 'operator');
    expect(guidebook.kesimpulan, 'Gunakan data yang valid.');
    expect(guidebook.sections, hasLength(1));
    expect(guidebook.sections.single.subjudul, 'Langkah awal');
  });

  test('menampilkan pesan backend untuk respons API gagal', () async {
    final api = GuidebookApi(
      baseUrl: 'http://localhost:5000',
      accessTokenProvider: () async => 'mobile-token',
      client: MockClient(
        (_) async =>
            http.Response(jsonEncode({'msg': 'Panduan tidak ditemukan.'}), 404),
      ),
    );

    await expectLater(
      api.getGuidebook(999),
      throwsA(
        isA<GuidebookApiException>()
            .having((error) => error.statusCode, 'statusCode', 404)
            .having((error) => error.message, 'message',
                'Panduan tidak ditemukan.'),
      ),
    );
  });
}
