import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models/auth_user.dart';

abstract interface class AuthTokenStorage {
  Future<String?> read();

  Future<void> write(String token);

  Future<void> delete();
}

class SecureAuthTokenStorage implements AuthTokenStorage {
  SecureAuthTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'usul_anggaran_access_token';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _tokenKey);

  @override
  Future<void> write(String token) =>
      _storage.write(key: _tokenKey, value: token);

  @override
  Future<void> delete() => _storage.delete(key: _tokenKey);
}

class AuthService {
  AuthService({
    required String baseUrl,
    AuthTokenStorage? tokenStorage,
    http.Client? client,
  })  : _baseUri = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
        _tokenStorage = tokenStorage ?? SecureAuthTokenStorage(),
        _client = client ?? http.Client();

  final Uri _baseUri;
  final AuthTokenStorage _tokenStorage;
  final http.Client _client;
  String? _sessionToken;

  Future<AuthUser> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final response = await _send(
      'login',
      method: 'POST',
      body: {'email': email, 'password': password},
    );
    final token = response['accessToken'];
    final data = response['data'];

    if (token is! String || token.isEmpty || data is! Map) {
      throw const AuthServiceException(
        'Format respons login dari server tidak valid.',
      );
    }

    final user = _parseUser(Map<String, dynamic>.from(data));
    if (rememberMe) {
      await _writeToken(token);
    } else {
      await _deleteToken();
    }
    _sessionToken = token;
    return user;
  }

  Future<AuthUser?> restoreSession() async {
    final token = await _readToken();
    if (token == null || token.isEmpty) return null;

    try {
      final response = await _send('me', token: token);
      final user = _parseUser(response);
      _sessionToken = token;
      return user;
    } on AuthServiceException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 404) {
        await _deleteToken();
        _sessionToken = null;
        return null;
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    final token = _sessionToken ?? await _readToken();
    try {
      if (token != null && token.isNotEmpty) {
        await _send('logout', method: 'DELETE', token: token);
      }
    } on AuthServiceException catch (error) {
      if (error.statusCode != 401 && error.statusCode != 404) rethrow;
    } finally {
      await _deleteToken();
      _sessionToken = null;
    }
  }

  Future<void> clearSavedSession() async {
    await _deleteToken();
    _sessionToken = null;
  }

  Future<String?> getAccessToken() async =>
      _sessionToken ?? await _readToken();

  Future<String?> _readToken() async {
    try {
      return await _tokenStorage.read();
    } on Exception catch (error) {
      throw AuthServiceException(
        'Sesi tidak dapat dibaca dari penyimpanan aman perangkat.',
        cause: error,
      );
    }
  }

  Future<void> _writeToken(String token) async {
    try {
      await _tokenStorage.write(token);
    } on Exception catch (error) {
      throw AuthServiceException(
        'Sesi tidak dapat disimpan dengan aman di perangkat.',
        cause: error,
      );
    }
  }

  Future<void> _deleteToken() async {
    try {
      await _tokenStorage.delete();
    } on Exception catch (error) {
      throw AuthServiceException(
        'Sesi tersimpan tidak dapat dihapus dari perangkat.',
        cause: error,
      );
    }
  }

  AuthUser _parseUser(Map<String, dynamic> json) {
    try {
      return AuthUser.fromJson(json);
    } on FormatException catch (error) {
      throw AuthServiceException(error.message);
    }
  }

  Future<Map<String, dynamic>> _send(
    String path, {
    String method = 'GET',
    String? token,
    Map<String, String>? body,
  }) async {
    final headers = <String, String>{};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (token != null) headers['Authorization'] = 'Bearer $token';

    late final http.Response response;
    try {
      final uri = _baseUri.resolve(path);
      final request = http.Request(method, uri)
        ..headers.addAll(headers)
        ..body = body == null ? '' : jsonEncode(body);
      final streamed = await _client.send(request).timeout(
            const Duration(seconds: 15),
          );
      response = await http.Response.fromStream(streamed);
    } on Exception catch (error) {
      throw AuthServiceException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet dan alamat API.',
        cause: error,
      );
    }

    Object? decoded;
    try {
      decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
    } on FormatException catch (error) {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AuthServiceException(
          'Server gagal memproses permintaan autentikasi.',
          statusCode: response.statusCode,
        );
      }
      throw AuthServiceException(
        'Server mengirim data autentikasi yang tidak valid.',
        cause: error,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = 'Autentikasi gagal. Coba lagi.';
      if (decoded is Map) {
        final serverMessage = decoded['msg'] ?? decoded['message'];
        if (serverMessage is String && serverMessage.isNotEmpty) {
          message = serverMessage;
        }
      }
      throw AuthServiceException(message, statusCode: response.statusCode);
    }

    if (decoded is! Map) {
      throw const AuthServiceException(
        'Format respons autentikasi dari server tidak valid.',
      );
    }
    try {
      return Map<String, dynamic>.from(decoded);
    } on TypeError catch (error) {
      throw AuthServiceException(
        'Format respons autentikasi dari server tidak valid.',
        cause: error,
      );
    }
  }
}

class AuthServiceException implements Exception {
  const AuthServiceException(
    this.message, {
    this.statusCode,
    this.cause,
  });

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => message;
}
