class AuthUser {
  static const roles = {
    'operator',
    'pimpinan_unit',
    'tim_sakip',
    'spi',
    'kpa',
    'superadmin',
  };

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.unitCode,
    this.unitName,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final int? unitCode;
  final String? unitName;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final name = json['nama_operator'];
    final email = json['email'];
    final role = json['role'];
    final rawUnitCode = json['kode_unit_kerja'];
    final unitCode = _asInt(rawUnitCode);
    final rawUnit = json['unit_kerja'];
    final unitName = rawUnit is Map ? rawUnit['unit_kerja'] : null;

    if (id == null ||
        name is! String ||
        name.isEmpty ||
        email is! String ||
        email.isEmpty ||
        role is! String ||
        !roles.contains(role) ||
        (rawUnitCode != null && unitCode == null) ||
        (unitName != null && unitName is! String)) {
      throw const FormatException('Format data akun dari server tidak valid.');
    }

    return AuthUser(
      id: id,
      name: name,
      email: email,
      role: role,
      unitCode: unitCode,
      unitName: unitName as String?,
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    return value == null ? null : int.tryParse('$value');
  }
}
