import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:usul_anggaran/features/auth/data/auth_service.dart';

class _MemoryTokenStorage implements AuthTokenStorage {
  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> delete() async => token = null;
}

void main() {
  test('login mengikuti kontrak operator dan menyimpan access token', () async {
    final storage = _MemoryTokenStorage();
    final service = AuthService(
      baseUrl: 'http://localhost:5000',
      tokenStorage: storage,
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/login');
        expect(request.headers['content-type'], 'application/json');
        expect(
          jsonDecode(request.body),
          {'email': 'operator@example.com', 'password': 'secret'},
        );
        return http.Response(
          jsonEncode({
            'accessToken': 'jwt-token',
            'data': {
              'id': 5,
              'nama_operator': 'Operator Unit',
              'email': 'operator@example.com',
              'role': 'operator',
              'kode_unit_kerja': 12,
            },
          }),
          200,
        );
      }),
    );

    final user = await service.login(
      email: 'operator@example.com',
      password: 'secret',
    );

    expect(user.id, 5);
    expect(user.name, 'Operator Unit');
    expect(user.role, 'operator');
    expect(user.unitCode, 12);
    expect(storage.token, 'jwt-token');
  });

  test('login tanpa Ingat Saya tidak menyimpan token setelah aplikasi ditutup',
      () async {
    final storage = _MemoryTokenStorage()..token = 'previous-token';
    final service = AuthService(
      baseUrl: 'http://localhost:5000',
      tokenStorage: storage,
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'accessToken': 'session-token',
            'data': {
              'id': 5,
              'nama_operator': 'Operator Unit',
              'email': 'operator@example.com',
              'role': 'operator',
              'kode_unit_kerja': 12,
            },
          }),
          200,
        ),
      ),
    );

    await service.login(
      email: 'operator@example.com',
      password: 'secret',
      rememberMe: false,
    );

    expect(storage.token, isNull);
  });

  test('memulihkan sesi melalui /me dengan bearer token', () async {
    final storage = _MemoryTokenStorage()..token = 'jwt-token';
    final service = AuthService(
      baseUrl: 'http://localhost:5000/',
      tokenStorage: storage,
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/me');
        expect(request.headers['authorization'], 'Bearer jwt-token');
        return http.Response(
          jsonEncode({
            'id': 5,
            'nama_operator': 'Operator Unit',
            'email': 'operator@example.com',
            'role': 'operator',
            'kode_unit_kerja': 12,
            'unit_kerja': {'kode_unit_kerja': 12, 'unit_kerja': 'Unit A'},
          }),
          200,
        );
      }),
    );

    final user = await service.restoreSession();

    expect(user?.unitName, 'Unit A');
    expect(storage.token, 'jwt-token');
  });

  test('logout mengirim token lalu menghapus sesi lokal', () async {
    final storage = _MemoryTokenStorage()..token = 'jwt-token';
    final service = AuthService(
      baseUrl: 'http://localhost:5000',
      tokenStorage: storage,
      client: MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/logout');
        expect(request.headers['authorization'], 'Bearer jwt-token');
        return http.Response(jsonEncode({'msg': 'Berhasil keluar'}), 200);
      }),
    );

    await service.logout();

    expect(storage.token, isNull);
  });

  test('token yang tidak valid dihapus saat memulihkan sesi', () async {
    final storage = _MemoryTokenStorage()..token = 'expired-token';
    final service = AuthService(
      baseUrl: 'http://localhost:5000',
      tokenStorage: storage,
      client: MockClient(
        (_) async =>
            http.Response(jsonEncode({'msg': 'Token tidak valid'}), 401),
      ),
    );

    expect(await service.restoreSession(), isNull);
    expect(storage.token, isNull);
  });
}
