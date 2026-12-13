import 'package:flutter/material.dart';
import '../../viewmodels/kotak_kunjungan.dart';
import '../widgets/kartu_hewan.dart';
import '../widgets/kartu_statistik.dart';
import 'daftar_hewan_screens.dart';
import 'detail_hewan_screens.dart';
import 'form_hewan_screens.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    // [NANTI DIGANTI VIEWMODEL] Dummy jadwal terdekat
    const dummyTerdekat = KotakKunjungan(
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
      deskripsi: 'Bulu putih',
      jenisPerawatan: 'Vaksin Tahunan',
      tanggal: '2026-12-20',
      catatan: 'Puasa 4 jam sebelum vaksin',
      selesai: false,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hewan Peliharaanku'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Expanded(child: KartuStatistik(judul: 'Belum Perawatan', nilai: '1')),
                SizedBox(width: 10),
                Expanded(child: KartuStatistik(judul: 'Selesai', nilai: '1')),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.pets),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DaftarHewanScreens()),
              ),
              label: const Text('Lihat Semua Peliharaan'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.add),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FormHewanScreens()),
              ),
              label: const Text('Tambah Hewan Peliharaan'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Pengingat Jadwal Pemeriksaan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            KartuHewan(
              kotak: dummyTerdekat,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DetailHewanScreens(kotak: dummyTerdekat),
                ),
              ),
              onToggleSelesai: () {},
              onUbah: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FormHewanScreens(kotakEdit: dummyTerdekat),
                ),
              ),
              onHapus: () {},
            ),
          ],
        ),
      ),
    );
  }
}
