import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../widgets/detail_row.dart';
import '../../widgets/section_card.dart';
import '../reservations/reservation_success_screen.dart';
import 'cabang_map_preview.dart';
import 'table_option_tile.dart';

class TableSelectionScreen extends StatefulWidget {
  const TableSelectionScreen({
    super.key,
    required this.api,
    required this.cabang,
    required this.onReservationCreated,
    required this.tables,
    required this.date,
    required this.duration,
    required this.selectedTime,
  });

  final ApiClient api;
  final Map<String, dynamic> cabang;
  final VoidCallback onReservationCreated;
  final List<Map<String, dynamic>> tables;
  final DateTime date;
  final int duration;
  final String selectedTime;

  @override
  State<TableSelectionScreen> createState() => _TableSelectionScreenState();
}

class _TableSelectionScreenState extends State<TableSelectionScreen> {
  final _note = TextEditingController();
  Map<String, dynamic>? _selectedTable;
  int? _selectedCapacity;
  bool _submitting = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _createReservation() async {
    if (_selectedTable == null) {
      toast(context, 'Pilih meja dahulu');
      return;
    }

    setState(() => _submitting = true);

    try {
      final response = await widget.api.post(
        '/reservasi',
        body: {
          'cabang_id': documentId(widget.cabang),
          'meja_id': _selectedTable!['id'],
          'tanggal_booking': formatDate(widget.date),
          'jam_mulai': widget.selectedTime,
          'durasi': widget.duration,
          'catatan': _note.text.trim().isEmpty ? null : _note.text.trim(),
        },
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ReservationSuccessScreen(
            reservation: response['data'] as Map<String, dynamic>,
            cabangName: widget.cabang['nama_cabang']?.toString() ?? 'Cabang',
            onBackToReservations: widget.onReservationCreated,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      showError(context, error);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableTables = widget.tables
        .where((table) => table['is_available'] == true)
        .toList();
    final capacities =
        widget.tables
            .map((table) => int.tryParse(table['kapasitas']?.toString() ?? ''))
            .whereType<int>()
            .toSet()
            .toList()
          ..sort();
    final filteredTables = _selectedCapacity == null
        ? widget.tables
        : widget.tables
              .where(
                (table) =>
                    int.tryParse(table['kapasitas']?.toString() ?? '') ==
                    _selectedCapacity,
              )
              .toList();
    final filteredAvailableTables = filteredTables
        .where((table) => table['is_available'] == true)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Meja')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CabangMapPreview(cabang: widget.cabang),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Ringkasan Reservasi',
            child: Column(
              children: [
                DetailRow(
                  icon: Icons.storefront_outlined,
                  label: 'Cabang',
                  value: widget.cabang['nama_cabang']?.toString() ?? '-',
                ),
                DetailRow(
                  icon: Icons.calendar_month_outlined,
                  label: 'Tanggal',
                  value: formatDate(widget.date),
                ),
                DetailRow(
                  icon: Icons.schedule_outlined,
                  label: 'Jam dan Durasi',
                  value: '${widget.selectedTime} (${widget.duration} jam)',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (widget.tables.isEmpty)
            const SectionCard(
              child: Column(
                children: [
                  Icon(
                    Icons.table_bar_outlined,
                    size: 52,
                    color: Colors.black38,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Belum ada meja',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Admin cabang perlu menambahkan meja dari web.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            )
          else ...[
            SectionCard(
              title: 'Filter Kapasitas',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('Semua (${widget.tables.length})'),
                    selected: _selectedCapacity == null,
                    backgroundColor: sage.withValues(alpha: 0.10),
                    selectedColor: sage,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: _selectedCapacity == null
                          ? Colors.white
                          : sageDark,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide(
                      color: _selectedCapacity == null ? sage : sageLight,
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedCapacity = null;
                        _selectedTable = null;
                      });
                    },
                  ),
                  for (final capacity in capacities)
                    ChoiceChip(
                      label: Text(
                        '$capacity orang (${_countTablesByCapacity(capacity)})',
                      ),
                      selected: _selectedCapacity == capacity,
                      backgroundColor: sage.withValues(alpha: 0.10),
                      selectedColor: sage,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        color: _selectedCapacity == capacity
                            ? Colors.white
                            : sageDark,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide(
                        color: _selectedCapacity == capacity
                            ? sage
                            : sageLight,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedCapacity = capacity;
                          _selectedTable = null;
                        });
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Meja Tersedia',
              child: Column(
                children: filteredTables.isEmpty
                    ? const [
                        Text(
                          'Tidak ada meja untuk kapasitas ini.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ]
                    : [
                        for (final table in filteredTables)
                          TableOptionTile(
                            table: table,
                            selected: _selectedTable == table,
                            onTap: table['is_available'] == true
                                ? () => setState(() => _selectedTable = table)
                                : null,
                          ),
                      ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${filteredAvailableTables.length} dari ${filteredTables.length} meja tersedia untuk filter ini. Total tersedia: ${availableTables.length}.',
              style: const TextStyle(color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Catatan (Opsional)',
              child: TextField(
                controller: _note,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  hintText: '',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _submitting ? null : _createReservation,
              label: const Text('Buat Reservasi'),
            ),
          ],
        ],
      ),
    );
  }

  int _countTablesByCapacity(int capacity) {
    return widget.tables.where((table) {
      return int.tryParse(table['kapasitas']?.toString() ?? '') == capacity;
    }).length;
  }
}
