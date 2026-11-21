import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/guidebook.dart';

abstract interface class GuidebookRepository {
  Future<List<Guidebook>> getGuidebooks();

  Future<Guidebook> getGuidebook(int id);

  Uri imageUri(String imagePath);
}

class GuidebookApi implements GuidebookRepository {
  GuidebookApi({
    required String baseUrl,
    required Future<String?> Function() accessTokenProvider,
    http.Client? client,
  })  : _baseUri = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
        _accessTokenProvider = accessTokenProvider,
        _client = client ?? http.Client();

  final Uri _baseUri;
  final Future<String?> Function() _accessTokenProvider;
  final http.Client _client;

  @override
  Future<List<Guidebook>> getGuidebooks() async {
    final response = await _get(_baseUri.resolve('guidebooks'));
    final decoded = _decodeResponse(response);

    if (decoded is! List) {
      throw const GuidebookApiException(
          'Format daftar panduan dari server tidak valid.');
    }

    try {
      return decoded
          .map(
            (item) => Guidebook.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false);
    } on FormatException catch (error) {
      throw GuidebookApiException(error.message);
    } on TypeError {
      throw const GuidebookApiException(
          'Format daftar panduan dari server tidak valid.');
    }
  }

  @override
  Future<Guidebook> getGuidebook(int id) async {
    final response = await _get(_baseUri.resolve('guidebooks/$id'));
    final decoded = _decodeResponse(response);

    if (decoded is! Map) {
      throw const GuidebookApiException(
          'Format detail panduan dari server tidak valid.');
    }

    try {
      return Guidebook.fromJson(Map<String, dynamic>.from(decoded));
    } on FormatException catch (error) {
      throw GuidebookApiException(error.message);
    } on TypeError {
      throw const GuidebookApiException(
          'Format detail panduan dari server tidak valid.');
    }
  }

  @override
  Uri imageUri(String imagePath) {
    final imageUri = Uri.parse(imagePath);
    return imageUri.hasScheme ? imageUri : _baseUri.resolveUri(imageUri);
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      final token = await _accessTokenProvider();
      return await _client.get(
        uri,
        headers: token == null ? null : {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 15));
    } on Exception catch (error) {
      throw GuidebookApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet dan alamat API.',
        cause: error,
      );
    }
  }

  Object? _decodeResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = 'Server gagal memuat panduan. Coba lagi.';
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['msg'] is String) {
          message = body['msg'] as String;
        } else if (body is Map && body['message'] is String) {
          message = body['message'] as String;
        }
      } on FormatException {
        // Use the friendly fallback message for non-JSON responses.
      }
      throw GuidebookApiException(message, statusCode: response.statusCode);
    }

    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw GuidebookApiException(
        'Server mengirim data panduan yang tidak valid.',
        cause: error,
      );
    }
  }
}

class GuidebookApiException implements Exception {
  const GuidebookApiException(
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
