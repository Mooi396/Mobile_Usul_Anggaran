// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../data/guidebook_api.dart';

class GuidebookImage extends StatelessWidget {
  const GuidebookImage({
    required this.repository,
    required this.imagePath,
    this.height,
    this.width,
    this.borderRadius = 16,
    super.key,
  });

  final GuidebookRepository repository;
  final String? imagePath;
  final double? height;
  final double? width;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    final placeholder = _placeholder();

    if (path == null) return placeholder;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        repository.imageUri(path).toString(),
        height: height,
        width: width,
        fit: BoxFit.cover,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) return child;
          return placeholder;
        },
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.menu_book_rounded,
        size: 32,
        color: Color(0xFF2563EB),
      ),
    );
  }
}
