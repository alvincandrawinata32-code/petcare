import '../models/hewan.dart';
import '../models/jadwal_perawatan.dart';
import '../models/jenis_hewan.dart';
import 'konversi_form.dart';
import 'kotak_kunjungan.dart';
import 'validasi_pet.dart';

class PenyusunKotak {
  const PenyusunKotak._();

  // Menyambung tiga daftar terpisah jadi satu daftar kotak, sudah terurut.
  // Satu jadwal = satu kotak. Hewan tanpa jadwal tidak jadi kotak.
  static List<KotakKunjungan> sambung({
    required List<Hewan> daftarHewan,
    required List<JadwalPerawatan> daftarJadwal,
    required List<JenisHewan> daftarJenis,
  }) {
    // Dua "buku catatan" supaya cari hewan dan nama jenis tinggal tanya id-nya.
    final Map<int, Hewan> hewanPerId = <int, Hewan>{};
    for (final Hewan h in daftarHewan) {
      final int? id = h.idHewan;
      if (id != null) hewanPerId[id] = h;
    }

    final Map<int, String> namaJenisPerId = <int, String>{
      for (final JenisHewan j in daftarJenis) j.idJenis: j.namaJenis,
    };

    final List<KotakKunjungan> hasil = <KotakKunjungan>[];
    for (final JadwalPerawatan jadwal in daftarJadwal) {
      final int? idJadwal = jadwal.idJadwal;
      final Hewan? hewan = hewanPerId[jadwal.idHewan];

      // Jadwal yatim (hewannya tidak ada) atau belum punya id: dilewati, tidak crash.
      if (idJadwal == null || hewan == null) continue;

      hasil.add(KotakKunjungan(
        idJadwal: idJadwal,
        idHewan: jadwal.idHewan,
        idJenis: hewan.idJenis,
        namaJenis: namaJenisPerId[hewan.idJenis] ?? '-', // jenis tidak ketemu -> "-"
        nama: hewan.nama,
        ras: hewan.ras,
        usiaBulan: hewan.usiaBulan,
        teksUsia: ValidasiPet.teksUsia(hewan.usiaBulan),
        jenisKelamin: hewan.jenisKelamin,
        berat: hewan.berat,
        deskripsi: hewan.deskripsi,
        jenisPerawatan: jadwal.jenisPerawatan,
        tanggal: KonversiForm.formatTanggal(jadwal.tanggal),
        catatan: jadwal.catatan,
        selesai: jadwal.selesai,
      ));
    }

    return urutkan(hasil);
  }

  // Belum di atas, selesai di bawah. Status sama: id_jadwal terbesar di atas.
  // Daftar asli nggak diubah, yang dikembalikan salinan yang sudah terurut.
  static List<KotakKunjungan> urutkan(List<KotakKunjungan> daftar) {
    final List<KotakKunjungan> salinan = List<KotakKunjungan>.of(daftar);
    salinan.sort((KotakKunjungan a, KotakKunjungan b) {
      if (a.selesai != b.selesai) {
        return a.selesai ? 1 : -1;
      }
      return b.idJadwal.compareTo(a.idJadwal);
    });
    return salinan;
  }
}