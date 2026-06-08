import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import 'reservation_card.dart';
import 'reservation_detail_screen.dart';

class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  late Future<List<Map<String, dynamic>>> _reservations;

  @override
  void initState() {
    super.initState();
    _reservations = _loadReservations();
  }

  Future<List<Map<String, dynamic>>> _loadReservations() async {
    final response = await widget.api.get('/my-reservasi');
    final data = response['data'] as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<void> _refreshReservations() async {
    final refreshed = _loadReservations();
    setState(() {
      _reservations = refreshed;
    });
    await refreshed;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshReservations,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _reservations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorState(
              message: snapshot.error.toString(),
              onRetry: () {
                setState(() => _reservations = _loadReservations());
              },
            );
          }

          final reservations = snapshot.data ?? [];
          if (reservations.isEmpty) {
            return const EmptyState(
              icon: Icons.event_note_outlined,
              title: 'Belum ada reservasi',
              body: 'Reservasi yang dibuat dari mobile akan muncul di sini.',
            );
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final reservation = reservations[index];
              return ReservationCard(
                reservation: reservation,
                onTap: () {
                  Navigator.of(context)
                      .push(
                        MaterialPageRoute(
                          builder: (_) => ReservationDetailScreen(
                            api: widget.api,
                            reservationId: documentId(reservation) ?? '',
                          ),
                        ),
                      )
                      .then((_) {
                        setState(() => _reservations = _loadReservations());
                      });
                },
              );
            },
          );
        },
      ),
    );
  }
}
