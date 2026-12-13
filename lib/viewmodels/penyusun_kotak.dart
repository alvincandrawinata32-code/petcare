import 'kotak_kunjungan.dart';

class PenyusunKotak {
  const PenyusunKotak._();

  // Belum di atas, selesai di bawah. Status sama: id_jadwal terbesar di atas.
  // Daftar asli nggak diubah, yang dikembalikan salinan yang sudah terurut.
  static List<KotakKunjungan> urutkan(List<KotakKunjungan> daftar) {
    final List<KotakKunjungan> salinan = List<KotakKunjungan>.of(daftar);
    salinan.sort((KotakKunjungan a, KotakKunjungan b) {
      if (a.selesai != b.selesai) {
        return a.selesai ? 1 : -1; // 1 = a ditaruh setelah b, -1 = a sebelum b
      }
      return b.idJadwal.compareTo(a.idJadwal); // besar dulu
    });
    return salinan;
  }
}