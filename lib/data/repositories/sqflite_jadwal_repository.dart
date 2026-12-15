import '../../models/jadwal_perawatan.dart';
import '../datasources/database_helper.dart';
import 'jadwal_repository.dart';

class SqfliteJadwalRepository implements JadwalRepository {
  final DatabaseHelper _databaseHelper;

  SqfliteJadwalRepository(this._databaseHelper);

  @override
  Future<List<JadwalPerawatan>> getAllJadwal() async {
    final db = await _databaseHelper.database;
    final maps = await db.query('jadwal_perawatan', orderBy: 'id_jadwal');
    return maps.map(JadwalPerawatan.fromMap).toList();
  }

  @override
  Future<int> insertJadwal(JadwalPerawatan jadwal) async {
    final db = await _databaseHelper.database;
    return await db.insert('jadwal_perawatan', jadwal.toMap());
  }

  @override
  Future<void> updateJadwal(JadwalPerawatan jadwal) async {
    final db = await _databaseHelper.database;
    final jumlah = await db.update(
      'jadwal_perawatan',
      jadwal.toMap(),
      where: 'id_jadwal = ?',
      whereArgs: [jadwal.idJadwal],
    );
    if (jumlah == 0) throw Exception('Jadwal tidak ditemukan');
  }

  @override
  Future<void> deleteJadwal(int idJadwal) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'jadwal_perawatan',
      where: 'id_jadwal = ?',
      whereArgs: [idJadwal],
    );
  }
}