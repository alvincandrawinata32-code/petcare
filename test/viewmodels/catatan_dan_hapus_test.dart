import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';

import 'fake_selektif.dart';

void main() {
  // "Hari ini" dikunci supaya hasil test selalu sama.
  final DateTime hariIni = DateTime(2026, 12, 13, 15, 30);

  late FakeSelektif fake;
  late PetViewModel vm;

  setUp(() {
    fake = FakeSelektif();
    vm = PetViewModel(
      jenisRepo: fake,
      hewanRepo: fake,
      jadwalRepo: fake,
      jam: () => hariIni,
    );
  });

  tearDown(() {
    vm.dispose();
  });

  // Isi satu kunjungan lewat fake, muat ke ViewModel, kembalikan kotaknya.
  Future<KotakKunjungan> siapkan(
    String nama, {
    bool selesai = false,
    String? catatan,
    DateTime? tanggal,
  }) async {
    final int idHewan = await fake.insertHewan(Hewan(
      idJenis: 4,
      nama: nama,
      usiaBulan: 15,
      jenisKelamin: 'Jantan',
    ));
    await fake.insertJadwal(JadwalPerawatan(
      idHewan: idHewan,
      jenisPerawatan: 'Vaksinasi',
      tanggal: tanggal ?? DateTime(2026, 12, 20),
      catatan: catatan,
      selesai: selesai,
    ));
    await vm.muatData();
    return vm.daftarKotak
        .firstWhere((KotakKunjungan k) => k.idHewan == idHewan);
  }

  Future<JadwalPerawatan> jadwalTersimpan() async =>
      (await fake.getAllJadwal()).single;

  List<String> nama(List<KotakKunjungan> daftar) =>
      daftar.map((KotakKunjungan k) => k.nama).toList();

  test('23. kunjungan selesai: catatan tersimpan dan dirapikan', () async {
    final KotakKunjungan kotak = await siapkan('Leo', selesai: true);

    expect(await vm.editCatatan(kotak, '  Sehat  '), isTrue);
    expect((await jadwalTersimpan()).catatan, 'Sehat');
  });

  test('24. kunjungan belum selesai: catatan ditolak', () async {
    final KotakKunjungan kotak = await siapkan('Leo');

    expect(await vm.editCatatan(kotak, 'Coba isi'), isFalse);
    expect(vm.pesanGalatAksi, isNotNull);
    expect((await jadwalTersimpan()).catatan, isNull);
  });

  test('25. hapus hanya kunjungan yang dipilih', () async {
    await siapkan('A');
    final KotakKunjungan b = await siapkan('B');
    vm.pilihKotak(b);

    expect(await vm.hapus(b), isTrue);
    expect(nama(vm.daftarKotak), <String>['A']);
    expect((await fake.getAllJadwal()).length, 1);
    expect(vm.kotakTerpilih, isNull);
  });

  test('26. hapus gagal: data tetap ada', () async {
    final KotakKunjungan kotak = await siapkan('Leo');
    fake.gagalDeleteHewan = true;

    expect(await vm.hapus(kotak), isFalse);
    expect(vm.pesanGalatAksi, isNotNull);
    expect(nama(vm.daftarKotak), <String>['Leo']);
  });

  test('30. catatan tampil hanya kalau kunjungan selesai', () async {
    final KotakKunjungan belum = await siapkan('A', catatan: 'Sehat');
    final KotakKunjungan sudah =
        await siapkan('B', selesai: true, catatan: 'Sehat');

    expect(belum.bisaAksesCatatan, isFalse);
    expect(belum.catatanTampil, isNull);
    expect(sudah.bisaAksesCatatan, isTrue);
    expect(sudah.catatanTampil, 'Sehat');
  });
}