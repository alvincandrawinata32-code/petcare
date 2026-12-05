import 'package:flutter/material.dart';

class KartuStatistik extends StatelessWidget{
  const KartuStatistik({
    super.key,
    required this.judul,
    required this.nilai,
  });

  final String judul;
  final String nilai;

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
                children: <Widget>[
                  Text(judul, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(nilai, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}