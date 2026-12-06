import '../../models/jenis_hewan.dart';
import '../../models/hewan.dart';
import '../../models/jadwal_perawatan.dart';
import '../repositories/jenis_repository.dart';
import '../repositories/hewan_repository.dart';
import '../repositories/jadwal_repository.dart';

class FakeRepository
    implements JenisRepository, HewanRepository, JadwalRepository {
      bool simulasiError = false;

      final List<JenisHewan> _jenis = [
        JenisHewan(idJenis: 1, namaJenis: 'Kucing'),
        JenisHewan(idJenis: 2, namaJenis: 'Anjing'),
        JenisHewan(idJenis: 3, namaJenis: 'Burung'),
        JenisHewan(idJenis: 4, namaJenis: 'Ikan'),
        JenisHewan(idJenis: 5, namaJenis: 'Reptil'),
        JenisHewan(idJenis: 6, namaJenis: 'Hamster'),
      ];

      final List<Hewan> _hewan = [];
      final List<JadwalPerawatan> _jadwal = [];

      int _nextIdHewan = 1;
      int _nextIdJadwal = 1;

      void _cekError() {
        if (simulasiError) {
          throw Exception('Terjadi kesalahan pada repository');
        }
      }

      // Jenis
      @override
      Future<List<JenisHewan>> getAllJenis() async {
        _cekError();
        return List.of(_jenis);
      }

      // Hewan
      @override
      Future<List<Hewan>> getAllHewan() async {
        _cekError();
        return List.of(_hewan);
      }

      @override
      Future<int> insertHewan(Hewan hewan) async {
        _cekError();
        final id = _nextIdHewan++;
        _hewan.add(hewan.copyWith(idHewan: id));
        return id;
      }

      @override
      Future<void> updateHewan(Hewan hewan) async {
        _cekError();
        final index = _hewan.indexWhere((h) => h.idHewan == hewan.idHewan);
        if (index != -1) throw Exception('Hewan tidak ditemukan');
        _hewan[index] = hewan;
      }

      @override
      Future<void> deleteHewan(int idHewan) async {
        _cekError();
        _hewan.removeWhere((h) => h.idHewan == idHewan);
        // Agar jika hewan dihapus, maka jadwal perawatan yang terkait dengan hewan tersebut juga dihapus
        _jadwal.removeWhere((j) => j.idHewan == idHewan);
      }

      // Jadwal
      @override
      Future<List<JadwalPerawatan>> getAllJadwal() async {
        _cekError();
        return List.of(_jadwal);
      }

      @override
      Future<int> insertJadwal(JadwalPerawatan jadwal) async {
        _cekError();
        final id = _nextIdJadwal++;
        _jadwal.add(jadwal.copyWith(idJadwal: id));
        return id;
      }

      @override
      Future<void> updateJadwal(JadwalPerawatan jadwal) async {
        _cekError();
        final index = _jadwal.indexWhere((j) => j.idJadwal == jadwal.idJadwal);
        if (index != -1) throw Exception('Jadwal tidak ditemukan');
        _jadwal[index] = jadwal;
      }

      @override
      Future<void> deleteJadwal(int idJadwal) async {
        _cekError();
        _jadwal.removeWhere((j) => j.idJadwal == idJadwal);
      }
}