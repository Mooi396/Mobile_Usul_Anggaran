class Guidebook {
  const Guidebook({
    required this.id,
    required this.judul,
    this.konten = '',
    this.gambar,
    this.kategori,
    this.sections = const <GuidebookSection>[],
    this.kesimpulan,
  });

  final int id;
  final String judul;
  final String konten;
  final String? gambar;
  final String? kategori;
  final List<GuidebookSection> sections;
  final String? kesimpulan;

  factory Guidebook.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId');
    final judul = json['judul'];
    final rawKonten = json['konten'];
    final rawKesimpulan = json['kesimpulan'];
    final rawGambar = json['gambar'] ?? json['url'];
    final kategori = json['kategori'] ?? json['role'];
    final gambar = _parseGambar(rawGambar, fallbackImage: json['image']);
    final rawSections = json['sections'];

    final sections = rawSections is List
        ? rawSections.map((section) {
            if (section is! Map) {
              throw const FormatException(
                  'Format section panduan tidak valid.');
            }
            return GuidebookSection.fromJson(
                Map<String, dynamic>.from(section));
          }).toList(growable: false)
        : const <GuidebookSection>[];

    final sectionContent = sections
        .map((section) => '${section.subjudul}\n${section.konten}'.trim())
        .where((content) => content.isNotEmpty)
        .join('\n\n');
    final kesimpulan =
        rawKesimpulan is String && rawKesimpulan.trim().isNotEmpty
            ? rawKesimpulan.trim()
            : null;

    if (id == null ||
        judul is! String ||
        (rawKonten != null && rawKonten is! String) ||
        (rawKesimpulan != null && rawKesimpulan is! String) ||
        (kategori != null && kategori is! String)) {
      throw const FormatException('Format data panduan tidak valid.');
    }

    final konten = rawKonten is String && rawKonten.trim().isNotEmpty
        ? rawKonten.trim()
        : sectionContent.isNotEmpty
            ? sectionContent
            : kesimpulan ?? '';

    return Guidebook(
      id: id,
      judul: judul,
      konten: konten,
      gambar: gambar,
      kategori: kategori as String?,
      sections: sections,
      kesimpulan: kesimpulan,
    );
  }

  static String? _parseGambar(Object? value, {Object? fallbackImage}) {
    value ??= fallbackImage;
    if (value == null) return null;
    if (value is String) {
      if (value.isEmpty) return null;
      final uri = Uri.tryParse(value);
      if (!value.contains('/') && uri != null && !uri.hasScheme) {
        return '/storage/guidebook/$value';
      }
      return value;
    }
    if (value is List) {
      for (final item in value) {
        if (item is! String) {
          throw const FormatException('Format gambar panduan tidak valid.');
        }
      }
      final images = value.cast<String>().where((image) => image.isNotEmpty);
      return images.isEmpty ? null : _parseGambar(images.first);
    }
    throw const FormatException('Format gambar panduan tidak valid.');
  }
}

class GuidebookSection {
  const GuidebookSection({
    required this.subjudul,
    required this.konten,
    this.image,
  });

  final String subjudul;
  final String konten;
  final String? image;

  factory GuidebookSection.fromJson(Map<String, dynamic> json) {
    final subjudul = json['subjudul'];
    final konten = json['konten'];
    final image = Guidebook._parseGambar(json['image']);

    if (subjudul is! String ||
        konten is! String ||
        (json['image'] != null && json['image'] is! String)) {
      throw const FormatException('Format section panduan tidak valid.');
    }

    return GuidebookSection(
      subjudul: subjudul,
      konten: konten,
      image: image,
    );
  }
}
