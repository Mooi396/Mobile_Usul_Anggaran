class Guidebook {
  const Guidebook({
    required this.id,
    required this.judul,
    this.konten = '',
    this.gambar,
    this.kategori,
  });

  final int id;
  final String judul;
  final String konten;
  final String? gambar;
  final String? kategori;

  factory Guidebook.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId');
    final judul = json['judul'];
    final rawKonten = json['konten'];
    final rawGambar = json['gambar'];
    final kategori = json['kategori'];
    final gambar = _parseGambar(rawGambar);

    if (id == null ||
        judul is! String ||
        (rawKonten != null && rawKonten is! String) ||
        (kategori != null && kategori is! String)) {
      throw const FormatException('Format data panduan tidak valid.');
    }

    return Guidebook(
      id: id,
      judul: judul,
      konten: rawKonten as String? ?? '',
      gambar: gambar,
      kategori: kategori as String?,
    );
  }

  static String? _parseGambar(Object? value) {
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    if (value is List) {
      for (final item in value) {
        if (item is! String) {
          throw const FormatException('Format gambar panduan tidak valid.');
        }
      }
      final images = value.cast<String>().where((image) => image.isNotEmpty);
      return images.isEmpty ? null : images.first;
    }
    throw const FormatException('Format gambar panduan tidak valid.');
  }
}
