import 'dart:convert';

import 'package:http/http.dart' as http;

abstract interface class VerificationRepository {
  Future<List<VerificationSubmission>> getSubmissions();

  Future<VerificationSubmissionDetail> getSubmission(int id);

  Future<String> decide(
    int id, {
    required String action,
    String? note,
  });
}

class VerificationApi implements VerificationRepository {
  VerificationApi({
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
  Future<List<VerificationSubmission>> getSubmissions() async {
    final decoded = await _request('GET', 'pengajuans');
    if (decoded is! List) {
      throw const VerificationApiException(
        'Format daftar pengajuan dari server tidak valid.',
      );
    }

    try {
      return decoded
          .map(
            (item) => VerificationSubmission.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false);
    } on FormatException catch (error) {
      throw VerificationApiException(error.message, cause: error);
    } on TypeError catch (error) {
      throw VerificationApiException(
        'Format daftar pengajuan dari server tidak valid.',
        cause: error,
      );
    }
  }

  @override
  Future<VerificationSubmissionDetail> getSubmission(int id) async {
    final decoded = await _request('GET', 'pengajuans/$id');
    if (decoded is! Map) {
      throw const VerificationApiException(
        'Format detail pengajuan dari server tidak valid.',
      );
    }

    try {
      return VerificationSubmissionDetail.fromJson(
        Map<String, dynamic>.from(decoded),
      );
    } on FormatException catch (error) {
      throw VerificationApiException(error.message, cause: error);
    } on TypeError catch (error) {
      throw VerificationApiException(
        'Format detail pengajuan dari server tidak valid.',
        cause: error,
      );
    }
  }

  @override
  Future<String> decide(
    int id, {
    required String action,
    String? note,
  }) async {
    if (!const {'approve', 'revise'}.contains(action)) {
      throw const VerificationApiException('Aksi verifikasi tidak valid.');
    }
    final decoded = await _request(
      'PATCH',
      'pengajuans/$id/verify',
      body: {
        'action': action,
        if (note != null) 'catatan_revisi': note,
      },
    );
    if (decoded is! Map) {
      throw const VerificationApiException(
        'Respons keputusan verifikasi tidak valid.',
      );
    }
    final message = decoded['msg'] ?? decoded['message'];
    if (message is! String || message.isEmpty) {
      throw const VerificationApiException(
        'Server tidak mengirim konfirmasi keputusan.',
      );
    }
    return message;
  }

  Future<Object?> _request(
    String method,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final token = await _accessTokenProvider();
    if (token == null || token.isEmpty) {
      throw const VerificationApiException(
        'Sesi login tidak tersedia. Silakan masuk kembali.',
      );
    }

    final headers = {
      'Authorization': 'Bearer $token',
      if (body != null) 'Content-Type': 'application/json',
    };

    late final http.Response response;
    try {
      final uri = _baseUri.resolve(path);
      if (method == 'GET') {
        response = await _client
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 15));
      } else {
        response = await _client
            .patch(uri, headers: headers, body: jsonEncode(body))
            .timeout(const Duration(seconds: 15));
      }
    } on Exception catch (error) {
      throw VerificationApiException(
        'Tidak dapat terhubung ke layanan verifikasi. Periksa koneksi dan alamat API.',
        cause: error,
      );
    }

    Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (error) {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw VerificationApiException(
          'Server gagal memproses permintaan verifikasi.',
          statusCode: response.statusCode,
        );
      }
      throw VerificationApiException(
        'Server mengirim data verifikasi yang tidak valid.',
        cause: error,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = 'Server gagal memproses permintaan verifikasi.';
      if (decoded is Map) {
        final serverMessage = decoded['msg'] ?? decoded['message'];
        if (serverMessage is String && serverMessage.isNotEmpty) {
          message = serverMessage;
        }
      }
      throw VerificationApiException(
        message,
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }
}

class VerificationSubmission {
  const VerificationSubmission({
    required this.id,
    required this.number,
    required this.totalAmount,
    required this.status,
    required this.currentPosition,
    required this.unitName,
  });

  final int id;
  final String number;
  final String totalAmount;
  final String status;
  final String currentPosition;
  final String? unitName;

  factory VerificationSubmission.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['pengajuan_id']);
    final number = json['nomor_pengajuan'];
    final amount = _asString(json['total_nominal_pengajuan']);
    final status = json['status'];
    final currentPosition = json['current_position'];
    final unit = json['unit_kerja'];
    final unitName = unit is Map ? unit['unit_kerja'] : null;

    if (id == null ||
        number is! String ||
        amount == null ||
        status is! String ||
        currentPosition is! String ||
        (unitName != null && unitName is! String)) {
      throw const FormatException('Data pengajuan dari server tidak valid.');
    }
    return VerificationSubmission(
      id: id,
      number: number,
      totalAmount: amount,
      status: status,
      currentPosition: currentPosition,
      unitName: unitName as String?,
    );
  }
}

class VerificationSubmissionDetail extends VerificationSubmission {
  const VerificationSubmissionDetail({
    required super.id,
    required super.number,
    required super.totalAmount,
    required super.status,
    required super.currentPosition,
    required super.unitName,
    required this.revisionNote,
    required this.items,
  });

  final String? revisionNote;
  final List<VerificationBudgetItem> items;

  factory VerificationSubmissionDetail.fromJson(Map<String, dynamic> json) {
    final submission = VerificationSubmission.fromJson(json);
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const FormatException('Rincian pengajuan dari server tidak valid.');
    }
    final note = json['catatan_revisi'];
    if (note != null && note is! String) {
      throw const FormatException('Catatan pengajuan dari server tidak valid.');
    }
    return VerificationSubmissionDetail(
      id: submission.id,
      number: submission.number,
      totalAmount: submission.totalAmount,
      status: submission.status,
      currentPosition: submission.currentPosition,
      unitName: submission.unitName,
      revisionNote: note as String?,
      items: rawItems
          .map(
            (item) => VerificationBudgetItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false),
    );
  }
}

class VerificationBudgetItem {
  const VerificationBudgetItem({
    required this.name,
    required this.volume,
    required this.unit,
    required this.totalAmount,
  });

  final String name;
  final String volume;
  final String? unit;
  final String totalAmount;

  factory VerificationBudgetItem.fromJson(Map<String, dynamic> json) {
    final name = json['nama_item'];
    final volume = _asString(json['volume']);
    final unit = json['nama_satuan'];
    final totalAmount = _asString(json['total_nominal']);
    if (name is! String ||
        volume == null ||
        totalAmount == null ||
        (unit != null && unit is! String)) {
      throw const FormatException('Rincian pengajuan dari server tidak valid.');
    }
    return VerificationBudgetItem(
      name: name,
      volume: volume,
      unit: unit as String?,
      totalAmount: totalAmount,
    );
  }
}

class VerificationApiException implements Exception {
  const VerificationApiException(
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

int? _asInt(Object? value) {
  if (value is int && value > 0) return value;
  if (value is String) return int.tryParse(value);
  return null;
}

String? _asString(Object? value) {
  if (value is String && value.isNotEmpty) return value;
  if (value is int && value >= 0) return '$value';
  return null;
}
