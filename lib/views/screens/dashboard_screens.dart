import 'package:flutter/material.dart';
import '../../viewmodels/kotak_kunjungan.dart';
import '../../viewmodels/pet_viewmodel.dart';
import '../widgets/kartu_hapus.dart';
import '../widgets/kartu_hewan.dart';
import '../widgets/kartu_statistik.dart';
import '../widgets/snackbar_aksi.dart'; 
import 'daftar_hewan_screens.dart';
import 'detail_hewan_screens.dart';
import 'form_hewan_screens.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.viewModel});

  final PetViewModel viewModel;

  Future<void> _toggleSelesai(
    BuildContext context,
    KotakKunjungan kotak,
  ) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await viewModel.ubahSelesai(kotak);
    tampilkanPesanAksi(messenger, viewModel);
  }
 
  void _konfirmasiHapus(BuildContext context, KotakKunjungan kotak) {
    tampilkanHapus(
      context: context,
      title: 'Hapus Jadwal & Hewan',
      content: 'Yakin ingin menghapus ${kotak.nama} (${kotak.jenisPerawatan})?',
      onConfirm: () async {
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        final bool berhasil = await viewModel.hapus(kotak);
        final bool adaGalat = tampilkanPesanAksi(messenger, viewModel);
        if (berhasil && !adaGalat) {
          messenger.showSnackBar(
            SnackBar(content: Text('${kotak.nama} berhasil dihapus')),
          );
        }
      },
    );
  }

  // ✖ _isi(...) DIHAPUS: itu milik layar Daftar, Dashboard tidak memakainya

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (BuildContext context, Widget? _) {
        final KotakKunjungan? terdekat = viewModel.jadwalTerdekat;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Hewan Peliharaanku'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (viewModel.statusLayar == StatusLayar.memuat)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(),
                  ),
                if (viewModel.statusLayar == StatusLayar.galat)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text(
                            viewModel.pesanGalatMuat ?? 'Data gagal dimuat.',
                          ),
                          TextButton(
                            onPressed: () => viewModel.muatData(),
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: KartuStatistik(
                        judul: 'Belum Perawatan',
                        nilai: '${viewModel.jumlahBelum}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: KartuStatistik(
                        judul: 'Selesai',
                        nilai: '${viewModel.jumlahSelesai}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.pets),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DaftarHewanScreens(viewModel: viewModel),
                    ),
                  ),
                  label: const Text('Lihat Semua Peliharaan'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormHewanScreens(viewModel: viewModel),
                    ),
                  ),
                  label: const Text('Tambah Hewan Peliharaan'),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Pengingat Jadwal Pemeriksaan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (terdekat == null)
                  const Text('Belum ada jadwal pemeriksaan.')
                else
                  KartuHewan(
                    kotak: terdekat,
                    onTap: () {
                      viewModel.pilihKotak(terdekat);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DetailHewanScreens(viewModel: viewModel),
                        ),
                      );
                    },
                    onToggleSelesai: () => _toggleSelesai(context, terdekat),
                    onUbah: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FormHewanScreens(
                          viewModel: viewModel,
                          kotakEdit: terdekat,
                        ),
                      ),
                    ),
                    onHapus: () => _konfirmasiHapus(context, terdekat),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
} // ✎ ini satu-satunya "}" penutup class, di paling bawah