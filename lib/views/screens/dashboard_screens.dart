import 'package:flutter/material.dart';
//import '../widgets/kartu_jadwal.dart';
import "../widgets/kartu_statistik.dart";
import 'daftar_hewan_screens.dart';
import 'form_hewan_screens.dart';

class DashboardScreen extends StatefulWidget {
    const DashboardScreen({
        super.key,
    });

    @override
    State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
    @override
    Widget build(BuildContext contest){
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
                  Expanded(child: KartuStatistik(judul: 'Peliharaan Saya', nilai: '0')),
                  Expanded(child: KartuStatistik(judul: 'Belum Perawatan', nilai: '0')),
                  SizedBox(width: 10),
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
                onPressed:() => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FormHewanScreens()),
                ), 
                label: const Text('Tambah Hewan Peliharaan'),
              ),
              const SizedBox(height: 20),
              const Text('Pengingat Jadwal Pemeriksaan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 8),
            // const KartuJadwal(
            //   nama: 'Mochi', 
            //   tanggal: '2 Desember', 
            //   jam: '07.00 WIB', 
            //   catatan: 'Perawatan Rutinan', 
            //   onUbah: onUbah, 
            //   onHapus: onHapus
            // ),
            ],
          ),
        ),
      );
    }
}

