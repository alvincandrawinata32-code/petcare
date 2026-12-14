import 'package:flutter/material.dart';
import '../../models/jenis_hewan.dart';
import '../../viewmodels/kotak_kunjungan.dart';
import '../../viewmodels/pet_viewmodel.dart';
import '../../viewmodels/validasi_pet.dart';
import '../widgets/snackbar_aksi.dart';

class FormHewanScreens extends StatefulWidget {
  const FormHewanScreens({super.key, required this.viewModel, this.kotakEdit});

  final PetViewModel viewModel;
  final KotakKunjungan? kotakEdit;

  @override
  State<FormHewanScreens> createState() => _FormHewanScreensState();
}

class _FormHewanScreensState extends State<FormHewanScreens> {
  final _namaHewanController = TextEditingController();
  final _rasHewanController = TextEditingController();
  final _usiaHewanController = TextEditingController();
  final _beratHewanController = TextEditingController();
  final _deskripsiHewanController = TextEditingController();
  final _jenisPerawatanHewanController = TextEditingController();
  final _tanggalPerawatanHewanController = TextEditingController();

  int? _idJenisTerpilih;
  String? _jenisKelaminTerpilih;
  DateTime? _tanggalTerpilih;

  @override
  void initState() {
    super.initState();
    final editHewan = widget.kotakEdit;
    if (editHewan != null) {
      _namaHewanController.text = editHewan.nama;
      _idJenisTerpilih = editHewan.idJenis;
      _jenisKelaminTerpilih = editHewan.jenisKelamin;
      _usiaHewanController.text = editHewan.usiaBulan.toString();
      _rasHewanController.text = editHewan.ras ?? '';
      _beratHewanController.text =
          editHewan.berat != null ? editHewan.berat.toString() : '';
      _deskripsiHewanController.text = editHewan.deskripsi ?? '';
      _jenisPerawatanHewanController.text = editHewan.jenisPerawatan;
      _tanggalTerpilih = DateTime.tryParse(editHewan.tanggal);
      _tanggalPerawatanHewanController.text = editHewan.tanggal;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.viewModel.bukaForm();
    });
  }

  @override
  void dispose() {
    _namaHewanController.dispose();
    _rasHewanController.dispose();
    _usiaHewanController.dispose();
    _beratHewanController.dispose();
    _deskripsiHewanController.dispose();
    _jenisPerawatanHewanController.dispose();
    _tanggalPerawatanHewanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final isEditing = widget.kotakEdit != null;
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggalTerpilih ?? DateTime.now(),
      firstDate: isEditing ? DateTime(2020) : DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (hasil != null) {
      setState(() {
        _tanggalTerpilih = hasil;
        final bulan = hasil.month.toString().padLeft(2, '0');
        final hari = hasil.day.toString().padLeft(2, '0');
        _tanggalPerawatanHewanController.text = '${hasil.year}-$bulan-$hari';
      });
    }
  }

  Future<void> _simpanForm() async {
    final PetViewModel vm = widget.viewModel;
    final KotakKunjungan? kotakEdit = widget.kotakEdit;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);

    final bool berhasil = kotakEdit == null
        ? await vm.tambah(
            nama: _namaHewanController.text,
            idJenis: _idJenisTerpilih,
            jenisKelamin: _jenisKelaminTerpilih,
            usiaTeks: _usiaHewanController.text,
            rasTeks: _rasHewanController.text,
            beratTeks: _beratHewanController.text,
            deskripsiTeks: _deskripsiHewanController.text,
            jenisPerawatan: _jenisPerawatanHewanController.text,
            tanggal: _tanggalTerpilih,
          )
        : await vm.editSpesifikasi(
            kotakEdit,
            nama: _namaHewanController.text,
            idJenis: _idJenisTerpilih,
            jenisKelamin: _jenisKelaminTerpilih,
            usiaTeks: _usiaHewanController.text,
            rasTeks: _rasHewanController.text,
            beratTeks: _beratHewanController.text,
            deskripsiTeks: _deskripsiHewanController.text,
            jenisPerawatan: _jenisPerawatanHewanController.text,
            tanggal: _tanggalTerpilih,
          );

    if (berhasil) {
      if (mounted) navigator.pop();
      final bool adaGalat = tampilkanPesanAksi(messenger, vm);
      if (!adaGalat) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              kotakEdit != null
                  ? 'Perubahan berhasil disimpan'
                  : 'Data hewan & jadwal berhasil ditambahkan',
            ),
          ),
        );
      }
      return;
    }

    if (vm.hasilSimpan == HasilSimpan.gagal) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(vm.pesanGagalSimpan ?? 'Data gagal disimpan.'),
        ),
      );
    }
    tampilkanPesanAksi(messenger, vm);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.kotakEdit != null;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (BuildContext context, Widget? _) {
        final PetViewModel vm = widget.viewModel;
        final Map<BidangForm, String> galat = vm.galatBidang;
        final List<JenisHewan> daftarJenis = vm.daftarJenis;

        final int? nilaiJenis =
            daftarJenis.any((JenisHewan j) => j.idJenis == _idJenisTerpilih)
                ? _idJenisTerpilih
                : null;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isEditing ? 'Edit Hewan & Jadwal' : 'Tambah Hewan & Jadwal',
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _namaHewanController,
                  decoration: InputDecoration(
                    labelText: 'Nama Hewan *',
                    border: const OutlineInputBorder(),
                    errorText: galat[BidangForm.nama],
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: nilaiJenis,
                  decoration: InputDecoration(
                    labelText: 'Jenis Hewan *',
                    border: const OutlineInputBorder(),
                    errorText: galat[BidangForm.jenis],
                  ),
                  items: daftarJenis
                      .map((JenisHewan j) => DropdownMenuItem<int>(
                            value: j.idJenis,
                            child: Text(j.namaJenis),
                          ))
                      .toList(),
                  onChanged: (val) => setState(() => _idJenisTerpilih = val),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _jenisKelaminTerpilih,
                  decoration: InputDecoration(
                    labelText: 'Jenis Kelamin *',
                    border: const OutlineInputBorder(),
                    errorText: galat[BidangForm.jenisKelamin],
                  ),
                  items: ValidasiPet.jenisKelaminValid
                      .map((jk) => DropdownMenuItem<String>(
                            value: jk,
                            child: Text(jk),
                          ))
                      .toList(),
                  onChanged: (val) =>
                      setState(() => _jenisKelaminTerpilih = val),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _usiaHewanController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Usia (dalam bulan, misal: 14) *',
                    border: const OutlineInputBorder(),
                    errorText: galat[BidangForm.usia],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _rasHewanController,
                  decoration: const InputDecoration(
                    labelText: 'Ras (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _beratHewanController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Berat Badan dalam kg (opsional, misal: 3.5)',
                    border: const OutlineInputBorder(),
                    errorText: galat[BidangForm.berat],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _deskripsiHewanController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi / Ciri Khusus (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _jenisPerawatanHewanController,
                  decoration: InputDecoration(
                    labelText: 'Jenis Perawatan (misal: Vaksin, Grooming) *',
                    border: const OutlineInputBorder(),
                    errorText: galat[BidangForm.jenisPerawatan],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _tanggalPerawatanHewanController,
                  readOnly: true,
                  onTap: _pilihTanggal,
                  decoration: InputDecoration(
                    labelText: 'Tanggal Jadwal *',
                    suffixIcon: const Icon(Icons.calendar_today),
                    border: const OutlineInputBorder(),
                    errorText: galat[BidangForm.tanggal],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: vm.sedangMenyimpan ? null : _simpanForm,
                  child: vm.sedangMenyimpan
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEditing ? 'Simpan Perubahan' : 'Simpan Data'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}