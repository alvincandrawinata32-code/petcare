import 'package:flutter/foundation.dart';

import 'kotak_kunjungan.dart';

// Pilihan filter status jadwal. Label dipakai widget untuk teks chip.
enum FilterStatus {
  semua('Semua'),
  belum('Belum'),
  selesai('Selesai');

  const FilterStatus(this.label);
  final String label;
}

// ViewModel Peran 4: hanya menyimpan pilihan cari & filter, lalu menyaring
// daftar kotak. Tidak tahu soal database/repository dan tidak berisi widget.
class SearchFilterViewModel extends ChangeNotifier {
  String _kataKunci = '';
  String? _jenisDipilih; // null = semua jenis
  FilterStatus _status = FilterStatus.semua;

  String get kataKunci => _kataKunci;
  String? get jenisDipilih => _jenisDipilih;
  FilterStatus get status => _status;

  bool get adaFilterAktif =>
      _kataKunci.isNotEmpty ||
      _jenisDipilih != null ||
      _status != FilterStatus.semua;

  void ubahKataKunci(String teks) {
    _kataKunci = teks.trim();
    notifyListeners();
  }

  // Kirim null untuk kembali ke "Semua jenis".
  void pilihJenis(String? namaJenis) {
    _jenisDipilih = namaJenis;
    notifyListeners();
  }

  void pilihStatus(FilterStatus status) {
    _status = status;
    notifyListeners();
  }

  void reset() {
    _kataKunci = '';
    _jenisDipilih = null;
    _status = FilterStatus.semua;
    notifyListeners();
  }

  // Nama jenis unik dari data, urut abjad. Dipakai untuk chip filter jenis.
  List<String> daftarJenis(List<KotakKunjungan> semua) {
    final List<String> hasil =
        semua.map((KotakKunjungan k) => k.namaJenis).toSet().toList();
    hasil.sort();
    return hasil;
  }

  // Inti fitur: kembalikan kotak yang lolos ketiga syarat.
  // Daftar asli tidak diubah, yang dikembalikan list baru.
  List<KotakKunjungan> terapkan(List<KotakKunjungan> semua) {
    return semua
        .where(_cocokKataKunci)
        .where(_cocokJenis)
        .where(_cocokStatus)
        .toList();
  }

  bool _cocokKataKunci(KotakKunjungan k) {
    if (_kataKunci.isEmpty) return true;
    final String cari = _kataKunci.toLowerCase();
    return k.nama.toLowerCase().contains(cari) ||
        (k.ras ?? '').toLowerCase().contains(cari) ||
        k.namaJenis.toLowerCase().contains(cari) ||
        k.jenisPerawatan.toLowerCase().contains(cari);
  }

  bool _cocokJenis(KotakKunjungan k) {
    if (_jenisDipilih == null) return true;
    return k.namaJenis == _jenisDipilih;
  }

  bool _cocokStatus(KotakKunjungan k) {
    switch (_status) {
      case FilterStatus.semua:
        return true;
      case FilterStatus.belum:
        return !k.selesai;
      case FilterStatus.selesai:
        return k.selesai;
    }
  }
}