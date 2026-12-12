import 'package:flutter/material.dart';

class FormHewanScreens extends StatefulWidget{
  final Map<String, dynamic>? EditHewan;
  const FormHewanScreens({super.key, this.EditHewan});

  @override
  State<FormHewanScreens> createState() => _FormHewanScreensState();
}

class _FormHewanScreensState extends State<FormHewanScreens>{
  final TextEditingController _namaHewanController = TextEditingController();
  final TextEditingController _jenisHewanController = TextEditingController();
  final TextEditingController _rasHewanController = TextEditingController();
  final TextEditingController _tanggalLahirHewanController = TextEditingController();
  final TextEditingController _jenisKelaminHewanController = TextEditingController();
  final TextEditingController _beratHewanController = TextEditingController();
  final TextEditingController _catatanHewanController = TextEditingController();

  @override
  void initState(){
    super.initState();
    if(widget.EditHewan != null){
      _namaHewanController.text = widget.EditHewan!['nama']??'';
      _jenisHewanController.text = widget.EditHewan!['jenis']??'';
      _rasHewanController.text = widget.EditHewan!['umur']??'';
      _tanggalLahirHewanController.text = widget.EditHewan!['tanggal lahir']??'';
      _jenisKelaminHewanController.text = widget.EditHewan!['jenis kelamin']??'';
      _beratHewanController.text = widget.EditHewan!['berat']??'';
      _catatanHewanController.text = widget.EditHewan!['catatan']??'';
    }
  }

  @override
  void dispose(){
    _namaHewanController.dispose();
    _jenisHewanController.dispose();
    _rasHewanController.dispose();
    _tanggalLahirHewanController.dispose();
    _jenisKelaminHewanController.dispose();
    _beratHewanController.dispose();
    _catatanHewanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    final isEditing = widget.EditHewan != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing? 'Edit Hewan' : 'Tambah Hewan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _namaHewanController,
              decoration: const InputDecoration(
                labelText: 'Nama Hewan',
                border: OutlineInputBorder(),
              ),
              // validator: (value){
              //   if(value == null || value.isEmpty){
              //     return 'Nama Hewan tidak boleh kosong';
              //   }
              //   return null;
              // }
            ),
            TextField(
              controller: _jenisHewanController,
              decoration: const InputDecoration(
                labelText: 'Jenis Hewan',
              ),
            ),
            TextField(
              controller: _rasHewanController,
              decoration: const InputDecoration(
                labelText: 'Ras Hewan',
              ),
            ),
            TextField(
              controller: _tanggalLahirHewanController,
              decoration: InputDecoration(
                labelText: 'Tanggal Lahir',
              ),
            ),
            TextField(
              controller: _jenisKelaminHewanController,
              decoration: InputDecoration(
                labelText: 'Jenis Kelamin',
              ),
            ),
            TextField(
              controller: _beratHewanController,
              decoration: InputDecoration(
                labelText: 'Berat Hewan(kg)',
              ),
            ),
            TextField(
              controller: _catatanHewanController,
              decoration: InputDecoration(
                labelText: 'Catatan',
              ),
            ),
          ],
        ),
      ),
    );
  }
}