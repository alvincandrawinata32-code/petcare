import 'package:flutter/material.dart';

class KartuJadwal extends StatelessWidget{
  const KartuJadwal({
    super.key,
    required this.nama,
    required this.tanggal,
    required this.jam,
    required this.catatan,
    required this.onUbah,
    required this.onHapus,
  });

  final String nama;
  final DateTime tanggal;
  final TimeOfDay jam;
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
                  Text(tanggal.toString()),
                  Text(jam.format(context)),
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
      ),
    );
  }
}