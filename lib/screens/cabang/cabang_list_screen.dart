import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../booking/booking_screen.dart';
import '../home/customer_home.dart';
import 'cabang_card.dart';
import 'promo_banner_carousel.dart';
import 'welcome_panel.dart';

class CabangListScreen extends StatefulWidget {
  const CabangListScreen({super.key, required this.api, required this.user});

  final ApiClient api;
  final Map<String, dynamic> user;

  @override
  State<CabangListScreen> createState() => _CabangListScreenState();
}

class _CabangListScreenState extends State<CabangListScreen> {
  late Future<List<Map<String, dynamic>>> _cabangs;

  @override
  void initState() {
    super.initState();
    _cabangs = _loadCabangs();
  }

  Future<List<Map<String, dynamic>>> _loadCabangs() async {
    final response = await widget.api.get('/cabangs');
    final data = response['data'] as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<void> _refreshCabangs() async {
    final refreshed = _loadCabangs();
    setState(() {
      _cabangs = refreshed;
    });
    await refreshed;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // HEADER COKLAT GRADIENT
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [brownDark, brown, brownLight],
            ),
          ),
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 20,
            left: 24,
            right: 24,
            bottom: 52,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image.asset(
                  'assets/logo_reservaseat.png',
                  width: 28,
                  height: 28,
                ),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ReservaSeat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Reservasi meja dengan mudah',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // OVERLAP WHITE CONTAINER
        Expanded(
          child: Container(
            transform: Matrix4.translationValues(0.0, -24.0, 0.0),
            decoration: const BoxDecoration(
              color: paper,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: RefreshIndicator(
                onRefresh: _refreshCabangs,
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _cabangs,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return ErrorState(
                        message: snapshot.error.toString(),
                        onRetry: () =>
                            setState(() => _cabangs = _loadCabangs()),
                      );
                    }

                    final cabangs = snapshot.data ?? [];
                    if (cabangs.isEmpty) {
                      return const EmptyState(
                        icon: Icons.store_mall_directory_outlined,
                        title: 'Belum ada cabang',
                        body: 'Admin master perlu membuat cabang dari web.',
                      );
                    }

                    return ListView(
                      padding: const EdgeInsets.only(bottom: 100),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                          child: WelcomePanel(user: widget.user),
                        ),
                        const SizedBox(height: 14),
                        const PromoBannerCarousel(),
                        const SizedBox(height: 20),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Pilih Cabang',
                            style: TextStyle(
                              color: ink,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final cabang in cabangs)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: CabangCard(
                              cabang: cabang,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => BookingScreen(
                                      api: widget.api,
                                      cabang: cabang,
                                      onReservationCreated: () {
                                        if (context.mounted) {
                                          context
                                              .findAncestorStateOfType<
                                                CustomerHomeState
                                              >()
                                              ?.showReservations();
                                        }
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
