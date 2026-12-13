// Nama kolom form yang bisa punya pesan error.
// enum = daftar pilihan tetap, jadi nggak perlu ngetik nama kolom pakai string.
enum BidangForm {
  nama,
  jenis,
  jenisKelamin,
  usia,
  berat,
  jenisPerawatan,
  tanggal,
}

class ValidasiPet {
  // Constructor private: class ini cuma kumpulan fungsi, nggak perlu dibuat objeknya.
  const ValidasiPet._();

  static const int usiaMinBulan = 1;
  static const int usiaMaksBulan = 240;

  static const List<String> jenisKelaminValid = <String>['Jantan', 'Betina'];

  // 15 -> "1 tahun 3 bulan", 12 -> "1 tahun", 5 -> "5 bulan"
  static String teksUsia(int bulan) {
    final int tahun = bulan ~/ 12; // ~/ = bagi lalu dibulatkan ke bawah
    final int sisa = bulan % 12; // % = sisa bagi
    if (tahun == 0) return '$sisa bulan';
    if (sisa == 0) return '$tahun tahun';
    return '$tahun tahun $sisa bulan';
  }

  // Mengecek semua kolom sekaligus (nggak berhenti di error pertama).
  // Hasil kosong = semua valid.
  // hariIni dikirim dari luar supaya bisa dites dengan tanggal tetap.
  // cekTanggalMasaLalu: true saat Tambah, false saat Edit.
  static Map<BidangForm, String> validasiForm({
    required String nama,
    required int? idJenis,
    required String? jenisKelamin,
    required String usiaTeks,
    required String beratTeks,
    required String jenisPerawatan,
    required DateTime? tanggal,
    required DateTime hariIni,
    required bool cekTanggalMasaLalu,
  }) {
    final Map<BidangForm, String> galat = <BidangForm, String>{};

    if (nama.trim().isEmpty) {
      galat[BidangForm.nama] = 'Nama wajib diisi';
    }

    if (idJenis == null) {
      galat[BidangForm.jenis] = 'Pilih jenis hewan';
    }

    if (jenisKelamin == null || !jenisKelaminValid.contains(jenisKelamin)) {
      galat[BidangForm.jenisKelamin] = 'Pilih jenis kelamin';
    }

    final int? usia = int.tryParse(usiaTeks.trim()); // "abc" atau "1.5" jadi null
    if (usia == null || usia < usiaMinBulan || usia > usiaMaksBulan) {
      galat[BidangForm.usia] = 'Usia harus $usiaMinBulan-$usiaMaksBulan bulan';
    }

    final String beratBersih = beratTeks.trim().replaceAll(',', '.'); // "2,5" boleh
    if (beratBersih.isNotEmpty) {
      final double? berat = double.tryParse(beratBersih);
      if (berat == null || !berat.isFinite || berat <= 0) {
        galat[BidangForm.berat] = 'Berat harus lebih dari 0';
      }
    }

    if (jenisPerawatan.trim().isEmpty) {
      galat[BidangForm.jenisPerawatan] = 'Jenis perawatan wajib diisi';
    }

    if (tanggal == null) {
      galat[BidangForm.tanggal] = 'Tanggal wajib diisi';
    } else if (cekTanggalMasaLalu && _hanyaTanggal(tanggal).isBefore(_hanyaTanggal(hariIni))) {
      galat[BidangForm.tanggal] = 'Tanggal tidak boleh masa lalu';
    }

    return galat;
  }

  // Buang jamnya, sisakan tanggalnya aja. Jadi "hari ini jam 15:30" tetap dianggap hari ini.
  static DateTime _hanyaTanggal(DateTime d) => DateTime(d.year, d.month, d.day);
}