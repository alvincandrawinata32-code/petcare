import 'package:flutter/material.dart';
import '../../viewmodels/kotak_kunjungan.dart';
import '../../viewmodels/pet_viewmodel.dart';
import '../widgets/kartu_hapus.dart';
import '../widgets/kartu_hewan.dart';
import '../widgets/snackbar_aksi.dart';
import 'detail_hewan_screens.dart';
import 'form_hewan_screens.dart';

class DaftarHewanScreens extends StatelessWidget {
  const DaftarHewanScreens({super.key, required this.viewModel});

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

  Widget _isi(BuildContext context) {
    switch (viewModel.statusLayar) {
      case StatusLayar.awal:
      case StatusLayar.memuat:
        return const Center(child: CircularProgressIndicator());
      case StatusLayar.galat:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(viewModel.pesanGalatMuat ?? 'Data gagal dimuat.'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => viewModel.muatData(),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      case StatusLayar.kosong:
        return const Center(
          child: Text('Belum ada jadwal perawatan hewan.'),
        );
      case StatusLayar.sukses:
        final List<KotakKunjungan> daftar = viewModel.daftarKotak;
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: daftar.length,
          itemBuilder: (BuildContext context, int index) {
            final KotakKunjungan kotak = daftar[index];
            return KartuHewan(
              kotak: kotak,
              onTap: () {
                viewModel.pilihKotak(kotak);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailHewanScreens(viewModel: viewModel),
                  ),
                );
              },
              onToggleSelesai: () => _toggleSelesai(context, kotak),
              onUbah: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FormHewanScreens(
                    viewModel: viewModel,
                    kotakEdit: kotak,
                  ),
                ),
              ),
              onHapus: () => _konfirmasiHapus(context, kotak),
            );
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (BuildContext context, Widget? _) {
        final bool bisaTambah = viewModel.statusLayar == StatusLayar.sukses ||
            viewModel.statusLayar == StatusLayar.kosong;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daftar Hewan Peliharaanku'),
          ),
          body: _isi(context),
          floatingActionButton: bisaTambah
              ? FloatingActionButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormHewanScreens(viewModel: viewModel),
                    ),
                  ),
                  child: const Icon(Icons.add),
                )
              : null,
        );
      },
    );
  }
}