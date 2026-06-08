import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../widgets/section_card.dart';

class ReservationQrCard extends StatelessWidget {
  const ReservationQrCard({super.key, required this.reservation});

  final Map<String, dynamic> reservation;

  @override
  Widget build(BuildContext context) {
    final code = reservation['kode_reservasi']?.toString() ?? '';

    if (code.isEmpty) {
      return const SizedBox.shrink();
    }

    return SectionCard(
      title: 'QR Reservasi',
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: dividerColor),
              ),
              child: Image.network(
                'https://api.qrserver.com/v1/create-qr-code/?size=190x190&data=${Uri.encodeComponent(code)}&color=1A1D23&bgcolor=FFFFFF&format=png',
                width: 190,
                height: 190,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const SizedBox(
                    width: 190,
                    height: 190,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    width: 190,
                    height: 190,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.wifi_off, size: 40, color: Colors.black38),
                          SizedBox(height: 8),
                          Text(
                            'QR gagal dimuat.\nPeriksa koneksi internet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            SelectableText(
              code,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
