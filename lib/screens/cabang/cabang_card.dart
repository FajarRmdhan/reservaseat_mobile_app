import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../widgets/ribbon_clipper.dart';

class CabangCard extends StatelessWidget {
  const CabangCard({super.key, required this.cabang, required this.onTap});

  final Map<String, dynamic> cabang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = cabang['status'] == 'active';
    final rawUrl = cabang['foto_cabang']?.toString();
    final imageUrl = fixImageUrl(rawUrl);
    // Debug: print URL to console
    // ignore: avoid_print
    print('[CabangCard] raw foto_cabang=$rawUrl → fixed=$imageUrl');

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.white,
          child: InkWell(
            onTap: isActive ? onTap : null,
            child: SizedBox(
              height: 180,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Background Image
                  if (imageUrl.isNotEmpty)
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        print('[CabangCard] Image error: $error');
                        return _buildPlaceholder();
                      },
                    )
                  else
                    _buildPlaceholder(),

                  // Dark Overlay at the bottom
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 100,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black87, Colors.transparent],
                        ),
                      ),
                    ),
                  ),

                  // Title and Address Ribbon
                  Positioned(
                    bottom: 16,
                    left: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // White Ribbon
                        ClipPath(
                          clipper: RibbonClipper(),
                          child: Container(
                            color: Colors.white,
                            padding: const EdgeInsets.only(
                              left: 16,
                              right: 32,
                              top: 8,
                              bottom: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.table_restaurant,
                                  color: Color(0xFF2E402B),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  cabang['nama_cabang']?.toString() ?? 'Cabang',
                                  style: const TextStyle(
                                    color: Color(0xFF2E402B),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Address Bar
                        Container(
                          color: const Color(0xFF3E2723), // Dark brown
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Text(
                            cabang['alamat']?.toString() ?? '-',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Inactive overlay
                  if (!isActive)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      child: const Center(
                        child: Icon(Icons.block, color: Colors.white, size: 48),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFE8EDE4),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.storefront, size: 48, color: sage.withOpacity(0.3)),
            const SizedBox(height: 8),
            Text(
              'Foto Cabang',
              style: TextStyle(
                color: sage.withOpacity(0.4),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
