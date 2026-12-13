import 'package:flutter/material.dart';
import '../../viewmodels/kotak_kunjungan.dart';
import '../widgets/kartu_hapus.dart';
import 'form_hewan_screens.dart';

class DetailHewanScreens extends StatelessWidget {
  final KotakKunjungan kotak;

  const DetailHewanScreens({
    super.key,
    required this.kotak,
  });

  void _tampilkanDialogEditCatatan(BuildContext context) {
    final catatanCtrl = TextEditingController(text: kotak.catatan ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Catatan Perawatan / Dokter'),
        content: TextField(
          controller: catatanCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Tulis catatan di sini...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              // [NANTI DIGANTI VIEWMODEL] Panggil viewModel.editCatatan(kotak, catatanCtrl.text)
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Catatan diperbarui')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adaCatatan = kotak.catatan != null && kotak.catatan!.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(kotak.nama),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FormHewanScreens(kotakEdit: kotak)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => tampilkanHapus(
              context: context,
              title: 'Hapus Data Peliharaan',
              content: 'Yakin ingin menghapus ${kotak.nama}?',
              onConfirm: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jenis: ${kotak.namaJenis}'),
                    const SizedBox(height: 6),
                    Text('Ras: ${kotak.ras ?? '-'}'),
                    const SizedBox(height: 6),
                    Text('Usia: ${kotak.teksUsia}'),
                    const SizedBox(height: 6),
                    Text('Jenis Kelamin: ${kotak.jenisKelamin ?? '-'}'),
                    const SizedBox(height: 6),
                    Text('Berat Badan: ${kotak.berat != null ? '${kotak.berat} kg' : '-'}'),
                    const SizedBox(height: 6),
                    Text('Deskripsi: ${kotak.deskripsi ?? '-'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Jadwal & Catatan',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        TextButton.icon(
                          onPressed: () => _tampilkanDialogEditCatatan(context),
                          icon: const Icon(Icons.note_alt_outlined),
                          label: const Text('Edit Catatan'),
                        ),
                      ],
                    ),
                    const Divider(),
                    Text('Perawatan: ${kotak.jenisPerawatan}'),
                    const SizedBox(height: 6),
                    Text('Tanggal: ${kotak.tanggal}'),
                    const SizedBox(height: 6),
                    Text('Status: ${kotak.selesai ? 'Selesai' : 'Belum Selesai'}'),
                    if (adaCatatan) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Catatan: ${kotak.catatan}',
                        style: const TextStyle(fontStyle: FontStyle.italic),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
