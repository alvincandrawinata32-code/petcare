import 'package:petcare/data/repositories/fake_repository.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/models/jenis_hewan.dart';

// Fake yang bisa dipaksa gagal di titik tertentu saja
// (FakeRepository bawaan cuma punya satu saklar "semua gagal").
class FakeSelektif extends FakeRepository {
  bool gagalInsertJadwal = false;
  bool gagalUpdateJadwal = false;
  bool gagalDeleteHewan = false;

  // Meniru penyegaran daftar yang gagal SETELAH aksi berhasil
  // (penyegaran selalu membaca daftar jenis, sedangkan aksi ubah/hapus tidak).
  bool gagalGetAllJenis = false;

  // Kalau diisi 2: updateHewan pertama sukses, yang kedua dan seterusnya gagal.
  // Dipakai buat meniru "rollback ikut gagal". Isi 1 = langsung gagal dari awal.
  int? updateHewanGagalMulaiPanggilanKe;
  int _panggilanUpdateHewan = 0;

  @override
  Future<List<JenisHewan>> getAllJenis() async {
    if (gagalGetAllJenis) throw Exception('getAllJenis dipaksa gagal');
    return super.getAllJenis();
  }

  @override
  Future<int> insertJadwal(JadwalPerawatan jadwal) async {
    if (gagalInsertJadwal) throw Exception('insertJadwal dipaksa gagal');
    return super.insertJadwal(jadwal);
  }

  @override
  Future<void> updateJadwal(JadwalPerawatan jadwal) async {
    if (gagalUpdateJadwal) throw Exception('updateJadwal dipaksa gagal');
    return super.updateJadwal(jadwal);
  }

  @override
  Future<void> updateHewan(Hewan hewan) async {
    _panggilanUpdateHewan++;
    final int? batas = updateHewanGagalMulaiPanggilanKe;
    if (batas != null && _panggilanUpdateHewan >= batas) {
      throw Exception('updateHewan dipaksa gagal');
    }
    return super.updateHewan(hewan);
  }

  @override
  Future<void> deleteHewan(int idHewan) async {
    if (gagalDeleteHewan) throw Exception('deleteHewan dipaksa gagal');
    return super.deleteHewan(idHewan);
  }
}