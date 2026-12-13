class KonversiForm {
  const KonversiForm._();

  // Panggil SETELAH validasi lolos. Kalau teksnya bukan angka, ini sengaja melempar
  // FormatException supaya bug (lupa validasi) ketahuan, bukan diam-diam salah.
  static int bacaUsia(String teks) => int.parse(teks.trim());

  // Kosong -> null (berat opsional). "2,5" dan "2.5" sama-sama jadi 2.5.
  static double? bacaBerat(String teks) {
    final String bersih = teks.trim().replaceAll(',', '.');
    if (bersih.isEmpty) return null;
    return double.parse(bersih);
  }

  // Untuk ras dan deskripsi: spasi di pinggir dibuang, kalau hasilnya kosong jadi null.
  static String? teksOpsional(String teks) {
    final String bersih = teks.trim();
    return bersih.isEmpty ? null : bersih;
  }

  // DateTime -> "2026-01-05" (format yang disimpan di database).
  static String formatTanggal(DateTime tanggal) {
    final String bulan = tanggal.month.toString().padLeft(2, '0');
    final String hari = tanggal.day.toString().padLeft(2, '0');
    return '${tanggal.year}-$bulan-$hari';
  }

  // "2026-01-05" -> DateTime. Teks rusak -> null (nggak crash).
  static DateTime? bacaTanggal(String teks) => DateTime.tryParse(teks);
}