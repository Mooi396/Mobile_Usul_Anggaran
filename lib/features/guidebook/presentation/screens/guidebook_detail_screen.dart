// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../data/guidebook_api.dart';
import '../../models/guidebook.dart';
import '../widgets/guidebook_image.dart';

class GuidebookDetailScreen extends StatefulWidget {
  const GuidebookDetailScreen({
    required this.guidebookId,
    required this.repository,
    super.key,
  });

  final int guidebookId;
  final GuidebookRepository repository;

  @override
  State<GuidebookDetailScreen> createState() => _GuidebookDetailScreenState();
}

class _GuidebookDetailScreenState extends State<GuidebookDetailScreen> {
  late Future<Guidebook> _guidebookFuture;

  @override
  void initState() {
    super.initState();
    _guidebookFuture = widget.repository.getGuidebook(widget.guidebookId);
  }

  void _reload() {
    setState(() {
      _guidebookFuture = widget.repository.getGuidebook(widget.guidebookId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Panduan',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: FutureBuilder<Guidebook>(
        future: _guidebookFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 52,
                      color: Color(0xFF2563EB),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Detail panduan belum dapat dimuat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF1E293B),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _reload,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final guidebook = snapshot.data;
          if (guidebook == null) {
            return const Center(child: Text('Panduan tidak ditemukan.'));
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              if (guidebook.gambar != null) ...[
                GuidebookImage(
                  repository: widget.repository,
                  imagePath: guidebook.gambar,
                  height: 230,
                  width: double.infinity,
                  borderRadius: 20,
                ),
                const SizedBox(height: 24),
              ],
              Text(
                guidebook.judul,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF1E293B),
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
              ),
              if (guidebook.konten.isNotEmpty) ...[
                const SizedBox(height: 16),
                if (guidebook.sections.isEmpty)
                  Text(
                    guidebook.konten,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFF475569),
                          height: 1.8,
                        ),
                  )
                else
                  ...guidebook.sections.map(
                    (section) => Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.subjudul,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: const Color(0xFF1E293B),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 8),
                          if (section.image != null) ...[
                            GuidebookImage(
                              repository: widget.repository,
                              imagePath: section.image,
                              height: 200,
                              width: double.infinity,
                              borderRadius: 16,
                            ),
                            const SizedBox(height: 12),
                          ],
                          Text(
                            section.konten,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: const Color(0xFF475569),
                                      height: 1.8,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              if (guidebook.kesimpulan != null &&
                  guidebook.kesimpulan!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Kesimpulan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF1E293B),
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  guidebook.kesimpulan!,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF475569),
                        height: 1.8,
                      ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
