import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/data/repositories/fake_repository.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/models/jenis_hewan.dart';

void main() {
  late FakeRepository repo;

  // Hewan contoh yang dipakai berulang di tiap test
  const hewanContoh = Hewan(
    idJenis: 4,
    nama: 'Mimi',
    usiaBulan: 12,
    jenisKelamin: JenisKelamin.betina,
  );

  setUp(() {
    repo = FakeRepository(); // repo baru & bersih sebelum tiap test
  });

  group('Jenis', () {
    test('berisi 6 data seed dengan ID tetap', () async {
      final jenis = await repo.getAllJenis();

      expect(jenis.length, 6);
      expect(jenis.first.idJenis, 1);
      expect(jenis.first.namaJenis, 'Ayam');
      expect(jenis.last.idJenis, 6);
      expect(jenis.last.namaJenis, 'Bebek');
    });
  });

  group('Hewan', () {
    test('insert lalu getAll, ID naik otomatis', () async {
      final id1 = await repo.insertHewan(hewanContoh);
      final id2 = await repo.insertHewan(hewanContoh);

      final semua = await repo.getAllHewan();

      expect(id1, 1);
      expect(id2, 2);
      expect(semua.length, 2);
      expect(semua.first.idHewan, 1);
      expect(semua.first.nama, 'Mimi');
    });

    test('update mengubah data hewan', () async {
      final id = await repo.insertHewan(hewanContoh);
      final lama = (await repo.getAllHewan()).first;

      await repo.updateHewan(
        Hewan(
          idHewan: id,
          idJenis: lama.idJenis,
          nama: 'Mimo',
          usiaBulan: lama.usiaBulan,
          jenisKelamin: lama.jenisKelamin,
        ),
      );

      final hasil = (await repo.getAllHewan()).first;
      expect(hasil.nama, 'Mimo');
    });

    test('update hewan yang tidak ada melempar exception', () async {
      final hewanTakAda = Hewan(
        idHewan: 99,
        idJenis: 4,
        nama: 'Hantu',
        usiaBulan: 1,
        jenisKelamin: JenisKelamin.jantan,
      );

      expect(() => repo.updateHewan(hewanTakAda), throwsException);
    });

    test('delete menghapus hewan', () async {
      final id = await repo.insertHewan(hewanContoh);

      await repo.deleteHewan(id);

      expect(await repo.getAllHewan(), isEmpty);
    });
  });

  group('Jadwal', () {
    test('insert lalu getAll, ID naik otomatis', () async {
      final idHewan = await repo.insertHewan(hewanContoh);

      final idJadwal = await repo.insertJadwal(
        JadwalPerawatan(
          idHewan: idHewan,
          jenisPerawatan: 'Vaksin',
          tanggal: DateTime(2026, 12, 10),
        ),
      );

      final semua = await repo.getAllJadwal();
      expect(idJadwal, 1);
      expect(semua.length, 1);
      expect(semua.first.selesai, false);
    });

    test('update jadwal: tandai selesai dan isi catatan', () async {
      final idHewan = await repo.insertHewan(hewanContoh);
      final idJadwal = await repo.insertJadwal(
        JadwalPerawatan(
          idHewan: idHewan,
          jenisPerawatan: 'Vaksin',
          tanggal: DateTime(2026, 12, 10),
        ),
      );

      await repo.updateJadwal(
        JadwalPerawatan(
          idJadwal: idJadwal,
          idHewan: idHewan,
          jenisPerawatan: 'Vaksin',
          tanggal: DateTime(2026, 12, 10),
          catatan: 'Sudah divaksin',
          selesai: true,
        ),
      );

      final hasil = (await repo.getAllJadwal()).first;
      expect(hasil.selesai, true);
      expect(hasil.catatan, 'Sudah divaksin');
    });

    test('delete menghapus jadwal', () async {
      final idHewan = await repo.insertHewan(hewanContoh);
      final idJadwal = await repo.insertJadwal(
        JadwalPerawatan(
          idHewan: idHewan,
          jenisPerawatan: 'Vaksin',
          tanggal: DateTime(2026, 12, 10),
        ),
      );

      await repo.deleteJadwal(idJadwal);

      expect(await repo.getAllJadwal(), isEmpty);
    });
  });

  group('Cascade', () {
    test('hapus hewan ikut menghapus jadwalnya', () async {
      final idHewan = await repo.insertHewan(hewanContoh);
      await repo.insertJadwal(
        JadwalPerawatan(
          idHewan: idHewan,
          jenisPerawatan: 'Vaksin',
          tanggal: DateTime(2026, 12, 10),
        ),
      );

      await repo.deleteHewan(idHewan);

      expect(await repo.getAllHewan(), isEmpty);
      expect(await repo.getAllJadwal(), isEmpty);
    });

    test('hapus hewan tidak menghapus jadwal hewan lain', () async {
      final id1 = await repo.insertHewan(hewanContoh);
      final id2 = await repo.insertHewan(hewanContoh);
      await repo.insertJadwal(
        JadwalPerawatan(
          idHewan: id1,
          jenisPerawatan: 'Vaksin',
          tanggal: DateTime(2026, 12, 10),
        ),
      );
      await repo.insertJadwal(
        JadwalPerawatan(
          idHewan: id2,
          jenisPerawatan: 'Periksa',
          tanggal: DateTime(2026, 12, 11),
        ),
      );

      await repo.deleteHewan(id1);

      final sisa = await repo.getAllJadwal();
      expect(sisa.length, 1);
      expect(sisa.first.idHewan, id2);
    });
  });

  group('simulasiError', () {
    test('semua method melempar exception saat flag aktif', () async {
      repo.simulasiError = true;

      expect(() => repo.getAllJenis(), throwsException);
      expect(() => repo.getAllHewan(), throwsException);
      expect(() => repo.insertHewan(hewanContoh), throwsException);
      expect(() => repo.getAllJadwal(), throwsException);
    });
  });

  group('Model toMap/fromMap', () {
    test('JenisHewan: toMap lalu fromMap menghasilkan data sama', () {
      const jenis = JenisHewan(idJenis: 4, namaJenis: 'Kucing');

      final hasil = JenisHewan.fromMap(jenis.toMap());

      expect(hasil.idJenis, 4);
      expect(hasil.namaJenis, 'Kucing');
    });

    test('Hewan: toMap memakai key snake_case sesuai PDM', () {
      final map = const Hewan(
        idHewan: 1,
        idJenis: 4,
        nama: 'Mimi',
        usiaBulan: 12,
        jenisKelamin: JenisKelamin.betina,
      ).toMap();

      expect(map['id_hewan'], 1);
      expect(map['id_jenis'], 4);
      expect(map['usia_bulan'], 12);
      expect(map['jenis_kelamin'], 'Betina');
    });

    test('Hewan: id_hewan tidak ikut di toMap kalau belum ada', () {
      final map = hewanContoh.toMap();

      expect(map.containsKey('id_hewan'), false);
    });

    test('Hewan: field nullable boleh kosong', () {
      final hewan = Hewan.fromMap({
        'id_hewan': 1,
        'id_jenis': 4,
        'nama': 'Mimi',
        'ras': null,
        'usia_bulan': 12,
        'jenis_kelamin': 'Betina',
        'berat': null,
        'deskripsi': null,
      });

      expect(hewan.ras, isNull);
      expect(hewan.berat, isNull);
      expect(hewan.deskripsi, isNull);
    });

    test('Hewan: berat bulat dari SQLite tetap terbaca sebagai double', () {
      final hewan = Hewan.fromMap({
        'id_hewan': 1,
        'id_jenis': 4,
        'nama': 'Mimi',
        'usia_bulan': 12,
        'jenis_kelamin': 'Betina',
        'berat': 5, // SQLite bisa mengembalikan int
      });

      expect(hewan.berat, 5.0);
    });

    test('JadwalPerawatan: selesai bool <-> 0/1 dan tanggal YYYY-MM-DD', () {
      final jadwal = JadwalPerawatan(
        idJadwal: 1,
        idHewan: 1,
        jenisPerawatan: 'Vaksin',
        tanggal: DateTime(2026, 12, 10),
        selesai: true,
      );

      final map = jadwal.toMap();
      expect(map['selesai'], 1);
      expect(map['tanggal'], '2026-12-10');

      final balik = JadwalPerawatan.fromMap(map);
      expect(balik.selesai, true);
      expect(balik.tanggal, DateTime(2026, 12, 10));
      expect(balik.catatan, isNull);
    });

    test('JadwalPerawatan: selesai 0 terbaca false', () {
      final jadwal = JadwalPerawatan.fromMap({
        'id_jadwal': 1,
        'id_hewan': 1,
        'jenis_perawatan': 'Vaksin',
        'tanggal': '2026-12-10',
        'catatan': null,
        'selesai': 0,
      });

      expect(jadwal.selesai, false);
    });
  });
}
