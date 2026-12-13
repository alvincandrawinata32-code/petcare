import 'package:flutter/material.dart';
import '../../viewmodels/kotak_kunjungan.dart';

class KartuHewan extends StatelessWidget {
  const KartuHewan({
    super.key,
    required this.kotak,
    required this.onTap,
    required this.onToggleSelesai,
    required this.onUbah,
    required this.onHapus,
  });

  final KotakKunjungan kotak;
  final VoidCallback onTap;
  final VoidCallback onToggleSelesai;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final bool adaCatatan =
        kotak.catatan != null && kotak.catatan!.trim().isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: kotak.selesai ? Colors.grey.shade100 : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Checkbox(
                value: kotak.selesai,
                onChanged: (_) => onToggleSelesai(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kotak.nama,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        decoration:
                            kotak.selesai ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${kotak.namaJenis}${kotak.ras != null && kotak.ras!.isNotEmpty ? ' • ${kotak.ras}' : ''} (${kotak.teksUsia})',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Perawatan: ${kotak.jenisPerawatan}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text('Tanggal: ${kotak.tanggal}'),
                    if (adaCatatan) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Catatan: ${kotak.catatan}',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: onUbah,
                tooltip: 'Edit',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: onHapus,
                tooltip: 'Hapus',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
