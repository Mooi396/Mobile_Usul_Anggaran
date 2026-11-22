import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:usul_anggaran/features/verification/data/verification_api.dart';

void main() {
  test('memuat antrean verifikasi dengan bearer token', () async {
    final api = VerificationApi(
      baseUrl: 'http://localhost:5000',
      accessTokenProvider: () async => 'reviewer-token',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/pengajuans');
        expect(request.headers['authorization'], 'Bearer reviewer-token');
        return http.Response(
          jsonEncode([
            {
              'pengajuan_id': 9,
              'nomor_pengajuan': 'USL/2026/12/0009',
              'total_nominal_pengajuan': '1500000',
              'status': 'pending',
              'current_position': 'tim_sakip',
              'unit_kerja': {'unit_kerja': 'Jurusan Informatika'},
            },
          ]),
          200,
        );
      }),
    );

    final submissions = await api.getSubmissions();

    expect(submissions.single.id, 9);
    expect(submissions.single.currentPosition, 'tim_sakip');
    expect(submissions.single.unitName, 'Jurusan Informatika');
  });

  test('memuat detail pengajuan dan mengirim keputusan verifikasi', () async {
    var requestCount = 0;
    final api = VerificationApi(
      baseUrl: 'http://localhost:5000/',
      accessTokenProvider: () async => 'reviewer-token',
      client: MockClient((request) async {
        requestCount++;
        expect(request.headers['authorization'], 'Bearer reviewer-token');
        if (request.method == 'GET') {
          expect(request.url.path, '/pengajuans/9');
          return http.Response(
            jsonEncode({
              'pengajuan_id': 9,
              'nomor_pengajuan': 'USL/2026/12/0009',
              'total_nominal_pengajuan': '1500000',
              'status': 'pending',
              'current_position': 'tim_sakip',
              'catatan_revisi': null,
              'items': [
                {
                  'nama_item': 'Pengadaan bahan',
                  'volume': 3,
                  'nama_satuan': 'Unit',
                  'total_nominal': '1500000',
                },
              ],
            }),
            200,
          );
        }

        expect(request.method, 'PATCH');
        expect(request.url.path, '/pengajuans/9/verify');
        expect(jsonDecode(request.body), {'action': 'approve'});
        return http.Response(
          jsonEncode({'msg': 'Pengajuan diteruskan.'}),
          200,
        );
      }),
    );

    final detail = await api.getSubmission(9);
    final message = await api.decide(9, action: 'approve');

    expect(detail.items.single.name, 'Pengadaan bahan');
    expect(detail.items.single.totalAmount, '1500000');
    expect(message, 'Pengajuan diteruskan.');
    expect(requestCount, 2);
  });

  test('menolak keputusan pengembalian tanpa catatan aksi yang valid',
      () async {
    final api = VerificationApi(
      baseUrl: 'http://localhost:5000',
      accessTokenProvider: () async => 'reviewer-token',
      client: MockClient((_) async => http.Response('{}', 200)),
    );

    await expectLater(
      api.decide(9, action: 'reject'),
      throwsA(isA<VerificationApiException>()),
    );
  });
}
