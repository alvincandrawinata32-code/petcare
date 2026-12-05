import 'package:flutter/material.dart';

class KartuHewan extends StatelessWidget{
  const KartuHewan({
    super.key,
    required this.nama,
    required this.jenis,
    required this.ras,
    required this.tanggalLahir,
    required this.jenisKelamin,
    required this.berat,
    required this.catatan,
    required this.onUbah,
    required this.onHapus,
  });

  final String nama;
  final String jenis;
  final String ras;
  final DateUtils tanggalLahir;
  final Enum jenisKelamin;
  final double berat;
  final String catatan;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context){
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(jenis),
                  Text(ras),
                  Text(tanggalLahir.toString()),
                  Text(jenisKelamin.toString()),
                  Text(berat.toString()),
                  Text(catatan),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: onUbah,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: onHapus,
            ),
          ],
        ),
      )
    );
  }
} 