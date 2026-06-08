import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../widgets/section_card.dart';
import 'cabang_photo_hero.dart';
import 'table_selection_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.api,
    required this.cabang,
    required this.onReservationCreated,
  });

  final ApiClient api;
  final Map<String, dynamic> cabang;
  final VoidCallback onReservationCreated;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _date = DateTime.now();
  int _duration = 1;
  bool _loadingJam = false;
  bool _loadingMeja = false;
  List<String> _times = [];
  String? _selectedTime;

  Future<void> _loadTimes() async {
    setState(() {
      _loadingJam = true;
      _times = [];
      _selectedTime = null;
    });

    try {
      final response = await widget.api.post(
        '/available-jam',
        body: {
          'cabang_id': documentId(widget.cabang),
          'tanggal_booking': formatDate(_date),
          'durasi': _duration,
        },
      );
      final data = response['data'] as List<dynamic>;
      setState(() => _times = data.map((item) => item.toString()).toList());
    } catch (error) {
      if (!mounted) return;
      showError(context, error);
    } finally {
      if (mounted) {
        setState(() => _loadingJam = false);
      }
    }
  }

  Future<void> _loadTables() async {
    if (_selectedTime == null) {
      toast(context, 'Pilih jam terlebih dahulu');
      return;
    }

    setState(() {
      _loadingMeja = true;
    });

    try {
      final response = await widget.api.post(
        '/available-meja',
        body: {
          'cabang_id': documentId(widget.cabang),
          'tanggal_booking': formatDate(_date),
          'jam_mulai': _selectedTime,
          'durasi': _duration,
        },
      );
      final data = response['data'] as List<dynamic>;

      if (!mounted) {
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TableSelectionScreen(
            api: widget.api,
            cabang: widget.cabang,
            onReservationCreated: widget.onReservationCreated,
            tables: data.cast<Map<String, dynamic>>(),
            date: _date,
            duration: _duration,
            selectedTime: _selectedTime!,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      showError(context, error);
    } finally {
      if (mounted) {
        setState(() => _loadingMeja = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Reservasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CabangPhotoHero(cabang: widget.cabang),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: const Text('Tanggal'),
                  subtitle: Text(formatDate(_date)),
                  trailing: const Icon(Icons.edit_calendar),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) {
                      setState(() {
                        _date = picked;
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),
                const Divider(height: 24),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _duration,
                  decoration: const InputDecoration(
                    labelText: 'Durasi',
                    prefixIcon: Icon(Icons.schedule_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('1 jam')),
                    DropdownMenuItem(value: 2, child: Text('2 jam')),
                    DropdownMenuItem(value: 3, child: Text('3 jam')),
                    DropdownMenuItem(value: 4, child: Text('4 jam')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _duration = value;
                      _times = [];
                      _selectedTime = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _loadingJam ? null : _loadTimes,
                  label: const Text('Cek Jam Tersedia'),
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
          ),
          if (_times.isNotEmpty) ...[
            const SizedBox(height: 14),
            SectionCard(
              title: 'Jam Tersedia',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final time in _times)
                    ChoiceChip(
                      label: Text(time),
                      selected: _selectedTime == time,
                      backgroundColor: sage.withValues(alpha: 0.10),
                      selectedColor: sage,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        color: _selectedTime == time ? Colors.white : sageDark,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide(
                        color: _selectedTime == time ? sage : sageLight,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedTime = time;
                        });
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _loadingMeja ? null : _loadTables,
              label: const Text('Cek Meja Tersedia'),
              icon: const Icon(Icons.table_bar),
            ),
          ],
        ],
      ),
    );
  }
}
