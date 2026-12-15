import 'package:flutter/material.dart';

import '../../viewmodels/kotak_kunjungan.dart';
import '../../viewmodels/pet_viewmodel.dart';
import '../../viewmodels/search_filter_viewmodel.dart';
import '../widgets/kartu_hapus.dart';
import '../widgets/kartu_hewan.dart';
import '../widgets/snackbar_aksi.dart';
import 'detail_hewan_screens.dart';
import 'form_hewan_screens.dart';

class DaftarHewanScreens extends StatefulWidget {
  const DaftarHewanScreens({super.key, required this.viewModel});

  final PetViewModel viewModel;

  @override
  State<DaftarHewanScreens> createState() => _DaftarHewanScreensState();
}

class _DaftarHewanScreensState extends State<DaftarHewanScreens> {
  // ViewModel cari & filter (Peran 4), khusus untuk layar ini.
  final SearchFilterViewModel _cari = SearchFilterViewModel();

  // Pegangan isi kolom cari, supaya nanti bisa dikosongkan saat reset.
  final TextEditingController _teksCari = TextEditingController();

  // Jalan pintas supaya kode lama yang menulis "viewModel" tetap jalan.
  PetViewModel get viewModel => widget.viewModel;

  @override
  void dispose() {
    _teksCari.dispose();
    _cari.dispose(); // dibuang saat layar ditutup, supaya tidak bocor memori
    super.dispose();
  }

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
        return const Center(child: Text('Belum ada jadwal perawatan hewan.'));
      case StatusLayar.sukses:
        // Daftar asli disaring dulu oleh ViewModel cari & filter.
        final List<KotakKunjungan> daftar = _cari.terapkan(
          viewModel.daftarKotak,
        );
        return Column(
          children: [
            _kolomCari(),
            _chipJenis(_cari.daftarJenis(viewModel.daftarKotak)),
            _chipStatus(),
            Expanded(child: _daftarKartu(daftar)),
          ],
        );
    }
  }

  // Kolom pencarian. Setiap huruf yang diketik dikirim ke ViewModel.
  Widget _kolomCari() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: TextField(
        controller: _teksCari,
        onChanged: _cari.ubahKataKunci,
        decoration: const InputDecoration(
          hintText: 'Cari nama, ras, jenis, atau perawatan',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
 //ARTANI
  // Baris chip yang bisa digeser ke samping kalau isinya banyak.
  Widget _barisChip(List<Widget> chip) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          for (final Widget c in chip)
            Padding(padding: const EdgeInsets.only(right: 8), child: c),
        ],
      ),
    );
  }

  // Chip filter jenis. Daftar jenisnya diambil dari data yang ada.
  Widget _chipJenis(List<String> semuaJenis) {
    return _barisChip([
      ChoiceChip(
        label: const Text('Semua jenis'),
        selected: _cari.jenisDipilih == null,
        onSelected: (_) => _cari.pilihJenis(null),
      ),
      for (final String jenis in semuaJenis)
        ChoiceChip(
          label: Text(jenis),
          selected: _cari.jenisDipilih == jenis,
          onSelected: (_) => _cari.pilihJenis(jenis),
        ),
    ]);
  }

  // Chip filter status jadwal: Semua / Belum / Selesai.
  Widget _chipStatus() {
    return _barisChip([
      for (final FilterStatus status in FilterStatus.values)
        ChoiceChip(
          label: Text(status.label),
          selected: _cari.status == status,
          onSelected: (_) => _cari.pilihStatus(status),
        ),
    ]);
  }

  Widget _daftarKartu(List<KotakKunjungan> daftar) {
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
              builder: (_) =>
                  FormHewanScreens(viewModel: viewModel, kotakEdit: kotak),
            ),
          ),
          onHapus: () => _konfirmasiHapus(context, kotak),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      // Layar digambar ulang kalau data berubah ATAU pilihan cari berubah.
      listenable: Listenable.merge([viewModel, _cari]),
      builder: (BuildContext context, Widget? _) {
        final bool bisaTambah =
            viewModel.statusLayar == StatusLayar.sukses ||
            viewModel.statusLayar == StatusLayar.kosong;

        return Scaffold(
          appBar: AppBar(title: const Text('Daftar Hewan Peliharaanku')),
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
