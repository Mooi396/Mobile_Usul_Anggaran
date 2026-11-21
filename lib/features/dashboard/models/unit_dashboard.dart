class UnitDashboard {
  const UnitDashboard({
    required this.unitName,
    required this.submissionCount,
    required this.pendingCount,
    required this.revisionCount,
    required this.approvedCount,
    required this.latestSubmissions,
  });

  final String unitName;
  final int submissionCount;
  final int pendingCount;
  final int revisionCount;
  final int approvedCount;
  final List<VerificationSubmission> latestSubmissions;

  factory UnitDashboard.fromJson(Map<String, dynamic> json) {
    final unit = json['unit'];
    final statuses = json['statuses'];
    final latest = json['latest'];

    if (unit is! Map || statuses is! Map || latest is! List) {
      throw const FormatException('Format dashboard unit tidak valid.');
    }

    final unitData = Map<String, dynamic>.from(unit);
    final statusData = Map<String, dynamic>.from(statuses);

    return UnitDashboard(
      unitName: _requiredString(unitData['unit_kerja']),
      submissionCount: _requiredCount(json['jumlah_pengajuan']),
      pendingCount: _statusCount(statusData, 'pending'),
      revisionCount: _statusCount(statusData, 'revision'),
      approvedCount: _statusCount(statusData, 'approved'),
      latestSubmissions: latest
          .map(
            (item) => VerificationSubmission.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false),
    );
  }
}

class VerificationSubmission {
  const VerificationSubmission({
    required this.id,
    required this.number,
    required this.totalAmount,
    required this.status,
    required this.currentPosition,
  });

  final int id;
  final String number;
  final String totalAmount;
  final String status;
  final String currentPosition;

  factory VerificationSubmission.fromJson(Map<String, dynamic> json) {
    final id = _requiredCount(json['pengajuan_id']);
    final number = _requiredString(json['nomor_pengajuan']);
    final amount = _requiredAmount(json['total_nominal_pengajuan']);
    final status = _requiredString(json['status']);
    final currentPosition = _requiredString(json['current_position']);

    return VerificationSubmission(
      id: id,
      number: number,
      totalAmount: amount,
      status: status,
      currentPosition: currentPosition,
    );
  }
}

int _statusCount(Map<String, dynamic> statuses, String key) {
  final value = statuses[key];
  if (value is! Map) {
    throw const FormatException('Ringkasan status pengajuan tidak valid.');
  }
  return _requiredCount(Map<String, dynamic>.from(value)['count']);
}

int _requiredCount(Object? value) {
  if (value is int && value >= 0) return value;
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null && parsed >= 0) return parsed;
  }
  throw const FormatException('Jumlah pengajuan dari server tidak valid.');
}

String _requiredString(Object? value) {
  if (value is String && value.isNotEmpty) return value;
  throw const FormatException('Data dashboard dari server tidak valid.');
}

String _requiredAmount(Object? value) {
  if (value is int && value >= 0) return '$value';
  if (value is String && RegExp(r'^\d+$').hasMatch(value)) return value;
  throw const FormatException('Nominal pengajuan dari server tidak valid.');
}
