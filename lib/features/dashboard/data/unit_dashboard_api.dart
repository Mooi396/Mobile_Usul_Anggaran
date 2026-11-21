import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/unit_dashboard.dart';

abstract interface class UnitDashboardRepository {
  Future<UnitDashboard> getDashboard();
}

class UnitDashboardApi implements UnitDashboardRepository {
  UnitDashboardApi({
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
  Future<UnitDashboard> getDashboard() async {
    final token = await _accessTokenProvider();
    if (token == null || token.isEmpty) {
      throw const UnitDashboardApiException(
        'Sesi login tidak tersedia. Silakan masuk kembali.',
      );
    }

    late final http.Response response;
    try {
      response = await _client.get(
        _baseUri.resolve('dashboard/unit'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 15));
    } on Exception catch (error) {
      throw UnitDashboardApiException(
        'Tidak dapat memuat dashboard. Periksa koneksi dan alamat API.',
        cause: error,
      );
    }

    Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (error) {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw UnitDashboardApiException(
          'Server gagal memuat dashboard.',
          statusCode: response.statusCode,
        );
      }
      throw UnitDashboardApiException(
        'Server mengirim data dashboard yang tidak valid.',
        cause: error,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = 'Server gagal memuat dashboard.';
      if (decoded is Map) {
        final serverMessage = decoded['msg'] ?? decoded['message'];
        if (serverMessage is String && serverMessage.isNotEmpty) {
          message = serverMessage;
        }
      }
      throw UnitDashboardApiException(
        message,
        statusCode: response.statusCode,
      );
    }

    if (decoded is! Map) {
      throw const UnitDashboardApiException(
        'Format dashboard dari server tidak valid.',
      );
    }

    try {
      return UnitDashboard.fromJson(Map<String, dynamic>.from(decoded));
    } on FormatException catch (error) {
      throw UnitDashboardApiException(error.message, cause: error);
    } on TypeError catch (error) {
      throw UnitDashboardApiException(
        'Format dashboard dari server tidak valid.',
        cause: error,
      );
    }
  }
}

class UnitDashboardApiException implements Exception {
  const UnitDashboardApiException(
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
