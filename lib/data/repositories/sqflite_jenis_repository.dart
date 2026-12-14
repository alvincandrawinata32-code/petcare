import '../../models/jenis_hewan.dart';
import '../datasources/database_helper.dart';
import 'jenis_repository.dart';

class SqfliteJenisRepository implements JenisRepository {
  final DatabaseHelper _databaseHelper;

  SqfliteJenisRepository(this._databaseHelper);

  @override
  Future<List<JenisHewan>> getAllJenis() async {
    final db = await _databaseHelper.database;
    final maps = await db.query('jenis_hewan', orderBy: 'id_jenis');
    return maps.map(JenisHewan.fromMap).toList();
  }
}
