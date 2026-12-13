import 'package:flutter/material.dart';
//import '../widgets/kartu_jadwal.dart';
//import '../widgets/kartu_hapus.dart';
import 'form_hewan_screens.dart';
import 'form_jadwal_screens.dart';

class DetailHewanScreens extends StatelessWidget{
  final Map<String, String> dataHewan;
  const DetailHewanScreens({
    super.key,
    required this.dataHewan,
  });

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text(dataHewan['nama'] ?? 'Detail Peliharan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FormHewanScreens(EditHewan: dataHewan,)),
            ), 
          ),
          // IconButton(
          //   icon: const Icon(Icons.delete),
          //   onPressed: () => tampilkanHapus(
          //     context: context, 
          //     title: 'Hapus Hewan Peliharaan', 
          //     content: dataHewan['nama'] ?? 'peliharaan', 
          //     onConfirm: () => Navigator.pop(context),
          //   ), 
          // ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsetsGeometry.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jenis/Ras: ${dataHewan['jenis'] ?? '-'}'),
                    const SizedBox(height: 6),
                    Text('Tanggal Lahir: ${dataHewan['tanggal'] ?? '-'}'),
                    const SizedBox(height: 6),
                    Text('Berat Badan: ${dataHewan['berat'] ?? '-'}'),
                    const SizedBox(height: 6),
                    Text('Catatan: ${dataHewan['catatan'] ?? '-'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Jadwal Perawatan', 
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FormJadwalScreens())
                  ), 
                  label: const Text('Tambah Jadwal'),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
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