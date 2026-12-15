import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper({this.factory, this.path});

  final DatabaseFactory? factory;
  final String? path;

  Future<Database>? _db;

  Future<Database> get database => _db ??= _buka();

  Future<Database> _buka() async {
    final DatabaseFactory pabrik = factory ?? databaseFactory;
    final String lokasi =
        path ?? join(await pabrik.getDatabasesPath(), 'petcare.db');

    return pabrik.openDatabase(
      lokasi,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (Database db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _buatTabel,
      ),
    );
  }

  Future<void> _buatTabel(Database db, int version) async {
    await db.execute('''
      CREATE TABLE jenis_hewan (
        id_jenis INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_jenis TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE hewan (
      id_hewan INTEGER PRIMARY KEY AUTOINCREMENT,
      id_jenis INTEGER NOT NULL REFERENCES jenis_hewan(id_jenis),
      nama TEXT NOT NULL,
      ras TEXT,
      usia_bulan INTEGER NOT NULL CHECK (usia_bulan BETWEEN 1 AND 240),
      jenis_kelamin TEXT NOT NULL CHECK (jenis_kelamin IN ('Jantan', 'Betina')),
      berat REAL,
      deskripsi TEXT
    )
    ''');

    await db.execute('''
      CREATE TABLE jadwal_perawatan (
        id_jadwal INTEGER PRIMARY KEY AUTOINCREMENT,
        id_hewan INTEGER NOT NULL REFERENCES hewan(id_hewan) ON DELETE CASCADE,
        jenis_perawatan TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        catatan TEXT,
        selesai INTEGER NOT NULL DEFAULT 0
      )
    ''');

    for (final String nama in <String>[
      'Ayam',
      'Sapi',
      'Kambing',
      'Kucing',
      'Anjing',
      'Bebek',
    ]) {
      await db.insert('jenis_hewan', <String, Object?>{'nama_jenis': nama});
    }
  }
}