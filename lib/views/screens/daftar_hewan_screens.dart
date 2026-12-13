import 'package:flutter/material.dart';
import '../widgets/kartu_hewan.dart';
//import '../widgets/kartu_hapus.dart';
import 'detail_hewan_screens.dart';
import 'form_hewan_screens.dart';

class DaftarHewanScreens extends StatelessWidget{
  const DaftarHewanScreens({super.key});

  @override
  Widget build(BuildContext context){
    final dataSementara = [
      {
        'nama': 'Coco',
        'jenis': 'Kucing',
        'ras': 'Kucing Persia',
        'Tanggal Lahir': '2 Agustus 2025',
        'jenis Kelamin': 'Jantan',
        'berat': '3 kg',
        'catatan': 'Alergi makanan daging',
      },
      {
        'nama': 'Mochi',
        'jenis': 'Kucing',
        'ras': 'Kucing Anggora',
        'Tanggal Lahir': '5 Agustus 2025',
        'jenis Kelamin': 'Jantan',
        'berat': '5 kg',
        'catatan': '-',
      }
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Hewan Peliharaanku'),
      ),
      body: ListView.builder(
        itemCount: dataSementara.length,
        itemBuilder: (context, index){
          final hewan = dataSementara[index];
          // return KartuHewan(
          //   nama: hewan['nama']!, 
          //   jenis: hewan['jenis']!, 
          //   ras: hewan['ras']!, 
          //   tanggalLahir: hewan['tanggal lahir']!, 
          //   jenisKelamin: hewan['jenis Kelamin']!, 
          //   berat: hewan['berat']!, 
          //   catatan: hewan['catatan']!, 
          //   onUbah: () => Navigator.push(
          //     context,
          //     MaterialPageRoute(builder: (_) => DetailHewanScreens(dataHewan: hewan)),
          //   ), 
          //   // onHapus: () => tampilkanHapus(
          //   //   context: context, 
          //   //   title: hewan['nama']!, 
          //   //   content: hewan['jenis']!, 
          //   //   onConfirm: (){
          //   //     ScaffoldMessenger.of(context).showSnackBar(
          //   //       SnackBar(content: Text('${hewan['nama']} berhasil dihapus')),
          //   //     );
          //   //   },
          //   // ),
          // );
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