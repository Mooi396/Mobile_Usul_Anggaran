class Guidebook {
  const Guidebook({
    required this.id,
    required this.judul,
    required this.konten,
    this.gambar,
  });

  final int id;
  final String judul;
  final String konten;
  final String? gambar;

  factory Guidebook.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId');
    final judul = json['judul'];
    final konten = json['konten'];
    final gambar = json['gambar'];

    if (id == null || judul is! String || konten is! String) {
      throw const FormatException('Format data panduan tidak valid.');
    }

    return Guidebook(
      id: id,
      judul: judul,
      konten: konten,
      gambar: gambar is String && gambar.isNotEmpty ? gambar : null,
    );
  }
}
