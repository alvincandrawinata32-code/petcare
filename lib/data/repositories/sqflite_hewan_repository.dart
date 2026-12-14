import '../../models/hewan.dart';
import '../datasources/database_helper.dart';
import 'hewan_repository.dart';

class SqfliteHewanRepository implements HewanRepository {
  final DatabaseHelper _databaseHelper;

  SqfliteHewanRepository(this._databaseHelper);

  @override
  Future<List<Hewan>> getAllHewan() async {
    final db = await _databaseHelper.database;
    final maps = await db.query('hewan', orderBy: 'id_hewan');
    return maps.map(Hewan.fromMap).toList();
  }

  @override
  Future<int> insertHewan(Hewan hewan) async {
    final db = await _databaseHelper.database;
    return await db.insert('hewan', hewan.toMap());
  }

  @override
  Future<void> updateHewan(Hewan hewan) async {
    final db = await _databaseHelper.database;
    final jumlah = await db.update(
      'hewan',
      hewan.toMap(),
      where: 'id_hewan = ?',
      whereArgs: [hewan.idHewan],
    );
    if (jumlah == 0) throw Exception('Hewan tidak ditemukan');
  }

  @override
  Future<void> deleteHewan(int idHewan) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'hewan',
      where: 'id_hewan = ?',
      whereArgs: [idHewan],
    );
  }
}