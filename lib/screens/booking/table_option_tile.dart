import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../widgets/status_pill.dart';

class TableOptionTile extends StatelessWidget {
  const TableOptionTile({
    super.key,
    required this.table,
    required this.selected,
    required this.onTap,
  });

  final Map<String, dynamic> table;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isAvailable = table['is_available'] == true;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? sage.withValues(alpha: 0.10) : Colors.white,
            border: Border.all(color: selected ? sage : Colors.black12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: isAvailable ? sage : Colors.grey,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Meja ${table['nomor_meja']}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Kapasitas ${table['kapasitas']} orang',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
              StatusPill(status: isAvailable ? 'available' : 'booked'),
            ],
          ),
        ),
      ),
    );
  }
}
