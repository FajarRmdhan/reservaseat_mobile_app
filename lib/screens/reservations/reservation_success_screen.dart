import 'package:flutter/material.dart';
import '../../core/constants.dart';
import 'reservation_card.dart';
import 'reservation_qr_card.dart';

class ReservationSuccessScreen extends StatelessWidget {
  const ReservationSuccessScreen({
    super.key,
    required this.reservation,
    required this.cabangName,
    required this.onBackToReservations,
  });

  final Map<String, dynamic> reservation;
  final String cabangName;
  final VoidCallback onBackToReservations;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success animation ring
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [sage, sageLight],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: sage.withOpacity(0.3),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 54,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Reservasi Berhasil!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Kode ${reservation['kode_reservasi'] ?? '-'} untuk $cabangName sudah dibuat.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: subtleGrey,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              ReservationQrCard(reservation: reservation),
              const SizedBox(height: 20),
              ReservationCard(reservation: reservation),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  onBackToReservations();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(Icons.receipt_long),
                label: const Text('Lihat Reservasi Saya'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
