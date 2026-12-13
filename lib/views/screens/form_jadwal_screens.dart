import 'package:flutter/material.dart';

class FormJadwalScreens extends StatefulWidget{
  final Map<String, dynamic>? editJadwal;
  const FormJadwalScreens({super.key, this.editJadwal});

  @override
  State<FormJadwalScreens> createState() => _FormJadwalScreensState(); 
}

class _FormJadwalScreensState extends State<FormJadwalScreens>{
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _namaJadwalController = TextEditingController();
  final TextEditingController _tanggalJadwalController = TextEditingController();
  final TextEditingController _keperluanJadwalController = TextEditingController();
  final TextEditingController _catatanJadwalController = TextEditingController();

  @override
  void initState(){
    super.initState();
    if(widget.editJadwal != null){
      _namaJadwalController.text = widget.editJadwal!['nama']??'';
      _tanggalJadwalController.text = widget.editJadwal!['tanggal']??'';
      _keperluanJadwalController.text = widget.editJadwal!['keperluan']??'';
      _catatanJadwalController.text = widget.editJadwal!['catatan']??'';
    }
  }

  @override
  void dispose(){
    _namaJadwalController.dispose();
    _tanggalJadwalController.dispose();
    _keperluanJadwalController.dispose();
    _catatanJadwalController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async{
    final hasil = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), 
      lastDate: DateTime(2030)
    );
    if(hasil != null){
      setState(() {
        _tanggalJadwalController.text = '${hasil.day}/${hasil.month}/${hasil.year}';
      });
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Jadwal Perawatan Hewan Anda'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tanggalJadwalController,
                readOnly: true,
                onTap: _pilihTanggal,
                decoration: const InputDecoration(
                  labelText: 'Tanggal Jadwal',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Pilih tanggal Perawatan' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _keperluanJadwalController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Keperluan Perawatan (ex. Vaksin, Grooming, Cek Rutin)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Keperluan Perawatan Wajib diisi' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: (){
                  if (_formKey.currentState!.validate()){
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Jadwal Perawatan Berhasil ditambahkan')),
                    );
                  }
                }, 
              child: const Text('Simpan Jadwal Anda'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}