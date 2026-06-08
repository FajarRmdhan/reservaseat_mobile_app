import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../widgets/detail_row.dart';
import '../../widgets/error_state.dart';
import '../../widgets/section_card.dart';
import '../../widgets/small_spinner.dart';
import '../../widgets/status_pill.dart';
import 'reservation_qr_card.dart';

class ReservationDetailScreen extends StatefulWidget {
  const ReservationDetailScreen({
    super.key,
    required this.api,
    required this.reservationId,
  });

  final ApiClient api;
  final String reservationId;

  @override
  State<ReservationDetailScreen> createState() =>
      _ReservationDetailScreenState();
}

class _ReservationDetailScreenState extends State<ReservationDetailScreen> {
  late Future<Map<String, dynamic>> _detail;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    _detail = _loadDetail();
  }

  Future<Map<String, dynamic>> _loadDetail() async {
    final response = await widget.api.get('/reservasi/${widget.reservationId}');
    return response['data'] as Map<String, dynamic>;
  }

  Future<void> _cancelReservation() async {
    setState(() => _cancelling = true);
    try {
      await widget.api.post('/reservasi/${widget.reservationId}/cancel');
      if (!mounted) return;
      toast(context, 'Reservasi dibatalkan');
      setState(() {
        _detail = _loadDetail();
      });
    } catch (error) {
      showError(context, error);
    } finally {
      if (mounted) {
        setState(() => _cancelling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Reservasi')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _detail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorState(
              message: snapshot.error.toString(),
              onRetry: () {
                setState(() {
                  _detail = _loadDetail();
                });
              },
            );
          }

          final detail = snapshot.data ?? {};
          final reservation =
              detail['reservasi'] as Map<String, dynamic>? ?? {};
          final table = detail['meja'] as Map<String, dynamic>? ?? {};
          final cabang = detail['cabang'] as Map<String, dynamic>? ?? {};
          final status = reservation['status']?.toString() ?? 'pending';
          final canCancel = status == 'pending' || status == 'paid';
          final canShowQr = status == 'pending' || status == 'checked_in';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            reservation['kode_reservasi']?.toString() ?? '-',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StatusPill(status: status),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DetailRow(
                      icon: Icons.storefront_outlined,
                      label: 'Cabang',
                      value: cabang['nama_cabang']?.toString() ?? '-',
                    ),
                    DetailRow(
                      icon: Icons.table_bar_outlined,
                      label: 'Meja',
                      value: table['nomor_meja']?.toString() ?? '-',
                    ),
                    DetailRow(
                      icon: Icons.calendar_month_outlined,
                      label: 'Tanggal',
                      value: reservation['tanggal_booking']?.toString() ?? '-',
                    ),
                    DetailRow(
                      icon: Icons.schedule_outlined,
                      label: 'Jam',
                      value:
                          '${reservation['jam_mulai'] ?? '-'} (${reservation['durasi'] ?? '-'} jam)',
                    ),
                  ],
                ),
              ),
              if (canShowQr) ...[
                const SizedBox(height: 16),
                ReservationQrCard(reservation: reservation),
              ],
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: canCancel && !_cancelling
                    ? _cancelReservation
                    : null,
                icon: _cancelling
                    ? const SmallSpinner()
                    : const Icon(Icons.cancel_outlined),
                label: const Text('Batalkan Reservasi'),
              ),
            ],
          );
        },
      ),
    );
  }
}
