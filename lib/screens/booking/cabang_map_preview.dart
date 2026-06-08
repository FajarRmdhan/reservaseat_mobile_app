import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';

class CabangMapPreview extends StatelessWidget {
  const CabangMapPreview({super.key, required this.cabang});

  final Map<String, dynamic> cabang;

  @override
  Widget build(BuildContext context) {
    final imageUrl = fixImageUrl(cabang['denah_cabang']?.toString());

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          color: ink,
          child: imageUrl.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.map_outlined, color: Colors.white, size: 46),
                      SizedBox(height: 8),
                      Text(
                        'Denah cabang belum tersedia',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                )
              : Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Text(
                        'Gambar denah tidak dapat dimuat',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
