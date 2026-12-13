import 'package:flutter/material.dart';
import '../../viewmodels/kotak_kunjungan.dart';
import '../widgets/kartu_hewan.dart';
import '../widgets/kartu_hapus.dart';
import 'detail_hewan_screens.dart';
import 'form_hewan_screens.dart';

class DaftarHewanScreens extends StatefulWidget {
  const DaftarHewanScreens({super.key});

  @override
  State<DaftarHewanScreens> createState() => _DaftarHewanScreensState();
}

class _DaftarHewanScreensState extends State<DaftarHewanScreens> {
  // [NANTI DIGANTI VIEWMODEL] Dummy data menggunakan KotakKunjungan asli
  final List<KotakKunjungan> _daftarKotak = [
    const KotakKunjungan(
      idJadwal: 1,
      idHewan: 1,
      idJenis: 1,
      namaJenis: 'Kucing',
      nama: 'Coco',
      ras: 'Persia',
      usiaBulan: 14,
      teksUsia: '1 tahun 2 bulan',
      jenisKelamin: 'Jantan',
      berat: 3.5,
      deskripsi: 'Bulu putih, mata biru',
      jenisPerawatan: 'Vaksin Tahunan',
      tanggal: '2026-12-20',
      catatan: 'Puasa 4 jam sebelum vaksin',
      selesai: false,
    ),
    const KotakKunjungan(
      idJadwal: 2,
      idHewan: 2,
      idJenis: 1,
      namaJenis: 'Kucing',
      nama: 'Mochi',
      ras: 'Anggora',
      usiaBulan: 8,
      teksUsia: '8 bulan',
      jenisKelamin: 'Betina',
      berat: 2.8,
      deskripsi: null,
      jenisPerawatan: 'Grooming Jamur',
      tanggal: '2026-12-10',
      catatan: 'Sudah dimandikan obat',
      selesai: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // [NANTI DIGANTI VIEWMODEL] Cek statusLayar (memuat, kosong, galat, sukses)
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Hewan Peliharaanku'),
      ),
      body: _daftarKotak.isEmpty
          ? const Center(child: Text('Belum ada jadwal perawatan hewan.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _daftarKotak.length,
              itemBuilder: (context, index) {
                final kotak = _daftarKotak[index];
                return KartuHewan(
                  kotak: kotak,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailHewanScreens(kotak: kotak),
                    ),
                  ),
                  onToggleSelesai: () {
                    // [NANTI DIGANTI VIEWMODEL] Panggil viewModel.ubahSelesai(kotak)
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Status ${kotak.nama} diubah')),
                    );
                  },
                  onUbah: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormHewanScreens(kotakEdit: kotak),
                    ),
                  ),
                  onHapus: () => tampilkanHapus(
                    context: context,
                    title: 'Hapus Jadwal & Hewan',
                    content: 'Yakin ingin menghapus ${kotak.nama} (${kotak.jenisPerawatan})?',
                    onConfirm: () {
                      // [NANTI DIGANTI VIEWMODEL] Panggil viewModel.hapus(kotak)
                      setState(() => _daftarKotak.removeAt(index));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${kotak.nama} berhasil dihapus')),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormHewanScreens()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
