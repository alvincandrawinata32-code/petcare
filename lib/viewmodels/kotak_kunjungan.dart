// Satu kotak = satu kunjungan (gabungan data hewan + jadwal + nama jenis).
// Isinya final semua: kalau ada yang berubah, daftar kotak disusun ulang, bukan diubah di tempat.
class KotakKunjungan {
  const KotakKunjungan({
    required this.idJadwal,
    required this.idHewan,
    required this.idJenis,
    required this.namaJenis,
    required this.nama,
    required this.ras,
    required this.usiaBulan,
    required this.teksUsia,
    required this.jenisKelamin,
    required this.berat,
    required this.deskripsi,
    required this.jenisPerawatan,
    required this.tanggal,
    required this.catatan,
    required this.selesai,
  });

  final int idJadwal;
  final int idHewan;
  final int idJenis;
  final String namaJenis; // "-" kalau jenis tidak ketemu
  final String nama;
  final String? ras;
  final int usiaBulan;
  final String teksUsia; // "1 tahun 3 bulan", sudah dihitung
  final String? jenisKelamin;
  final double? berat;
  final String? deskripsi;
  final String jenisPerawatan;
  final String tanggal; // "YYYY-MM-DD"
  final String? catatan;
  final bool selesai;

  
  // Catatan dokter hanya bisa diakses setelah kunjungan selesai.
  // Datanya tetap tersimpan kalau centang dibatalkan, hanya tidak ditampilkan.
  bool get bisaAksesCatatan => selesai;

  // Catatan yang boleh ditampilkan: null kalau belum selesai atau kosong.
  String? get catatanTampil {
    final String? isi = catatan;
    if (!selesai || isi == null || isi.trim().isEmpty) return null;
    return isi;
  }
}