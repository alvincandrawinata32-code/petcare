import 'package:flutter/material.dart';
import '../../viewmodels/kotak_kunjungan.dart';
import '../../viewmodels/pet_viewmodel.dart';
import '../widgets/kartu_hapus.dart';
import '../widgets/snackbar_aksi.dart';
import 'form_hewan_screens.dart';

class DetailHewanScreens extends StatelessWidget {
  const DetailHewanScreens({super.key, required this.viewModel});

  final PetViewModel viewModel;

  void _tampilkanDialogEditCatatan(BuildContext context, KotakKunjungan kotak) {
    final TextEditingController catatanCtrl =
        TextEditingController(text: kotak.catatan ?? '');
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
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
            onPressed: () async {
              final String teks = catatanCtrl.text;
              Navigator.pop(ctx);
              final bool berhasil = await viewModel.editCatatan(kotak, teks);
              final bool adaGalat = tampilkanPesanAksi(messenger, viewModel);
              if (berhasil && !adaGalat) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Catatan diperbarui')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _konfirmasiHapus(BuildContext context, KotakKunjungan kotak) {
    tampilkanHapus(
      context: context,
      title: 'Hapus Data Peliharaan',
      content: 'Yakin ingin menghapus ${kotak.nama}?',
      onConfirm: () async {
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        final NavigatorState navigator = Navigator.of(context);
        final bool berhasil = await viewModel.hapus(kotak);
        final bool adaGalat = tampilkanPesanAksi(messenger, viewModel);
        if (!berhasil) return;
        navigator.pop();
        if (!adaGalat) {
          messenger.showSnackBar(
            SnackBar(content: Text('${kotak.nama} berhasil dihapus')),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (BuildContext context, Widget? _) {
        final KotakKunjungan? kotak = viewModel.kotakTerpilih;

        if (kotak == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail')),
            body: const Center(child: Text('Data tidak ditemukan.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(kotak.nama),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FormHewanScreens(
                      viewModel: viewModel,
                      kotakEdit: kotak,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _konfirmasiHapus(context, kotak),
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
                        Text(
                          'Berat Badan: ${kotak.berat != null ? '${kotak.berat} kg' : '-'}',
                        ),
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
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                                                        if (kotak.bisaAksesCatatan)
                              TextButton.icon(
                                onPressed: () =>
                                    _tampilkanDialogEditCatatan(context, kotak),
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
                        Text(
                          'Status: ${kotak.selesai ? 'Selesai' : 'Belum Selesai'}',
                        ),
                                                const SizedBox(height: 8),
                        if (!kotak.bisaAksesCatatan)
                          const Text(
                            'Catatan dokter bisa diisi setelah kunjungan selesai '
                            '(centang selesai dulu).',
                            style: TextStyle(fontStyle: FontStyle.italic),
                          )
                        else if (kotak.catatanTampil != null)
                          Text(
                            'Catatan: ${kotak.catatanTampil}',
                            style: const TextStyle(fontStyle: FontStyle.italic),
                          )
                        else
                          const Text(
                            'Belum ada catatan dokter.',
                            style: TextStyle(fontStyle: FontStyle.italic),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}