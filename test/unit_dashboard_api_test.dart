import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:usul_anggaran/features/dashboard/data/unit_dashboard_api.dart';

void main() {
  test('memuat dashboard unit dan mengirim bearer token', () async {
    final api = UnitDashboardApi(
      baseUrl: 'http://localhost:5000',
      accessTokenProvider: () async => 'operator-token',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/dashboard/unit');
        expect(request.headers['authorization'], 'Bearer operator-token');
        return http.Response(
          jsonEncode({
            'unit': {
              'kode_unit_kerja': 12,
              'unit_kerja': 'Jurusan Informatika',
            },
            'jumlah_pengajuan': 3,
            'statuses': {
              'draft': {'count': 0, 'amount': '0'},
              'pending': {'count': 2, 'amount': '3000000'},
              'revision': {'count': 1, 'amount': '500000'},
              'approved': {'count': 0, 'amount': '0'},
              'rejected': {'count': 0, 'amount': '0'},
            },
            'latest': [
              {
                'pengajuan_id': 9,
                'nomor_pengajuan': 'USL/2026/12/0009',
                'total_nominal_pengajuan': '1500000',
                'status': 'pending',
                'current_position': 'tim_sakip',
              },
            ],
          }),
          200,
        );
      }),
    );

    final dashboard = await api.getDashboard();

    expect(dashboard.unitName, 'Jurusan Informatika');
    expect(dashboard.submissionCount, 3);
    expect(dashboard.pendingCount, 2);
    expect(dashboard.revisionCount, 1);
    expect(dashboard.latestSubmissions.single.currentPosition, 'tim_sakip');
    expect(dashboard.latestSubmissions.single.totalAmount, '1500000');
  });

  test('menolak memuat dashboard tanpa token sesi', () async {
    final api = UnitDashboardApi(
      baseUrl: 'http://localhost:5000',
      accessTokenProvider: () async => null,
      client: MockClient((_) async => http.Response('{}', 200)),
    );

    await expectLater(
      api.getDashboard(),
      throwsA(
        isA<UnitDashboardApiException>().having(
          (error) => error.message,
          'message',
          'Sesi login tidak tersedia. Silakan masuk kembali.',
        ),
      ),
    );
  });
}
