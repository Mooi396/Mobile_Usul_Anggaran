// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../data/guidebook_api.dart';
import '../../models/guidebook.dart';

class GuidebookModules extends StatefulWidget {
  const GuidebookModules({
    required this.repository,
    required this.userRole,
    super.key,
  });

  final GuidebookRepository repository;
  final String userRole;

  @override
  State<GuidebookModules> createState() => _GuidebookModulesState();
}

class _GuidebookModulesState extends State<GuidebookModules> {
  late Future<List<Guidebook>> _guidebooksFuture;

  @override
  void initState() {
    super.initState();
    _guidebooksFuture = widget.repository.getGuidebooks();
  }

  @override
  void didUpdateWidget(covariant GuidebookModules oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.repository != oldWidget.repository ||
        widget.userRole != oldWidget.userRole) {
      _guidebooksFuture = widget.repository.getGuidebooks();
    }
  }

  void _reload() {
    setState(() {
      _guidebooksFuture = widget.repository.getGuidebooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder<List<Guidebook>>(
          future: _guidebooksFuture,
          builder: (context, snapshot) {
            final guidebooks = snapshot.data ?? const <Guidebook>[];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.library_books_outlined,
                      color: Color(0xFF1458D4),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Modul Petunjuk Penggunaan',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ),
                    Text(
                      snapshot.connectionState == ConnectionState.waiting
                          ? 'MEMUAT'
                          : '${guidebooks.length} PANDUAN',
                      style: const TextStyle(
                        color: Color(0xFF1458D4),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (snapshot.hasError)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Daftar panduan belum dapat dimuat.',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            snapshot.error.toString(),
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              height: 1.4,
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _reload,
                              child: const Text('Coba lagi'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (guidebooks.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Belum ada panduan untuk kategori ${_guidebookCategory(widget.userRole)}.',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                    ),
                  )
                else
                  ...guidebooks.map(
                    (guidebook) => _GuidebookModuleCard(
                      guidebook: guidebook,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _GuidebookModuleCard extends StatelessWidget {
  const _GuidebookModuleCard({required this.guidebook});

  final Guidebook guidebook;

  @override
  Widget build(BuildContext context) {
    final summary = guidebook.konten.trim();
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(68, 0, 16, 16),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.menu_book_outlined,
            color: Color(0xFF1458D4),
          ),
        ),
        title: Text(
          guidebook.judul,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF172B4D),
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          summary.isEmpty ? 'Buka untuk melihat panduan' : summary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF64748B)),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              summary.isEmpty ? 'Konten panduan belum tersedia.' : summary,
              style: const TextStyle(
                color: Color(0xFF475569),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _guidebookCategory(String role) {
  switch (role) {
    case 'operator':
      return 'Operator';
    case 'pimpinan_unit':
      return 'Pimpinan Unit';
    case 'tim_sakip':
      return 'Tim SAKIP';
    case 'spi':
      return 'SPI';
    case 'kpa':
      return 'KPA';
    default:
      return role;
  }
}
