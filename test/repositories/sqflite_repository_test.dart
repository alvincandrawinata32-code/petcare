import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/data/datasources/database_helper.dart';
import 'package:petcare/data/repositories/sqflite_jenis_repository.dart';
import 'package:petcare/data/repositories/sqflite_hewan_repository.dart';
import 'package:petcare/data/repositories/sqflite_jadwal_repository.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseHelper helper;
  late SqfliteJenisRepository jenisRepo;
  late SqfliteHewanRepository hewanRepo;
  late SqfliteJadwalRepository jadwalRepo;

  const Hewan mimi = Hewan(
    idJenis: 4,
    nama: 'Mimi',
    usiaBulan: 12,
    jenisKelamin: 'Betina',
  );

  JadwalPerawatan vaksin(int idHewan) => JadwalPerawatan(
    idHewan: idHewan,
    jenisPerawatan: 'Vaksin',
    tanggal: DateTime(2026, 12, 14),
  );

  setUpAll(sqfliteFfiInit);

  setUp(() {
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    jenisRepo = SqfliteJenisRepository(helper);
    hewanRepo = SqfliteHewanRepository(helper);
    jadwalRepo = SqfliteJadwalRepository(helper);
  });

  tearDown(() async => (await helper.database).close());

    test('data awal berisi 6 jenis, urut id', () async {
    final jenis = await jenisRepo.getAllJenis();

    expect(
      jenis.map((j) => j.namaJenis).toList(),
      ['Ayam', 'Sapi', 'Kambing', 'Kucing', 'Anjing', 'Bebek'],
    );
    expect(jenis.map((j) => j.idJenis).toList(), [1, 2, 3, 4, 5, 6]);
  });

  test('tambah hewan mengembalikan id dan data tersimpan', () async {
    final id = await hewanRepo.insertHewan(mimi);

    final hewan = (await hewanRepo.getAllHewan()).single;
    expect(hewan.idHewan, id);
    expect(hewan.nama, 'Mimi');
  });

  test('update hewan mengubah data', () async {
    final id = await hewanRepo.insertHewan(mimi);

    await hewanRepo.updateHewan(Hewan(
      idHewan: id,
      idJenis: 4,
      nama: 'Mimo',
      usiaBulan: 13,
      jenisKelamin: 'Betina',
    ));

    expect((await hewanRepo.getAllHewan()).single.nama, 'Mimo');
  });

  test('update jadwal: selesai dan catatan tersimpan', () async {
    final idHewan = await hewanRepo.insertHewan(mimi);
    final idJadwal = await jadwalRepo.insertJadwal(vaksin(idHewan));

    await jadwalRepo.updateJadwal(JadwalPerawatan(
      idJadwal: idJadwal,
      idHewan: idHewan,
      jenisPerawatan: 'Vaksin',
      tanggal: DateTime(2026, 12, 20),
      catatan: 'Aman',
      selesai: true,
    ));

    final jadwal = (await jadwalRepo.getAllJadwal()).single;
    expect(jadwal.selesai, isTrue);
    expect(jadwal.catatan, 'Aman');
  });

  test('update jadwal yang tidak ada melempar exception', () async {
    await expectLater(
      jadwalRepo.updateJadwal(vaksin(1).copyWith(idJadwal: 99)),
      throwsException);
  });

  test('delete jadwal menghapus jadwal saja', () async {
    final idHewan = await hewanRepo.insertHewan(mimi);
    final idJadwal = await jadwalRepo.insertJadwal(vaksin(idHewan));

    await jadwalRepo.deleteJadwal(idJadwal);

    expect(await jadwalRepo.getAllJadwal(), isEmpty);
    expect(await hewanRepo.getAllHewan(), hasLength(1));
  });

  test('hapus hewan ikut menghapus jadwalnya saja', () async {
    final id1 = await hewanRepo.insertHewan(mimi);
    final id2 = await hewanRepo.insertHewan(mimi);
    await jadwalRepo.insertJadwal(vaksin(id1));
    await jadwalRepo.insertJadwal(vaksin(id2));

    await hewanRepo.deleteHewan(id1);

    expect((await hewanRepo.getAllHewan()).single.idHewan, id2);
    expect((await jadwalRepo.getAllJadwal()).single.idHewan, id2);
  });
}

