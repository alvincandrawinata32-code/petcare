import '../../models/jadwal_perawatan.dart';

abstract class JadwalRepository {
  Future<List<JadwalPerawatan>> getAllJadwal();

  Future<int> insertJadwal(JadwalPerawatan jadwal);

  Future<void> updateJadwal(JadwalPerawatan jadwal);
  Future<void> deleteJadwal(int idJadwal);
}