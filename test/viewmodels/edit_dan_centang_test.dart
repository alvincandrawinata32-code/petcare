import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';
import 'package:petcare/viewmodels/validasi_pet.dart';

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

  Future<bool> edit(
    KotakKunjungan kotak, {
    String nama = 'Leo Baru',
    DateTime? tanggal,
  }) {
    return vm.editSpesifikasi(
      kotak,
      nama: nama,
      idJenis: 5,
      jenisKelamin: 'Betina',
      usiaTeks: '30',
      rasTeks: '',
      beratTeks: '4',
      deskripsiTeks: '',
      jenisPerawatan: 'Pemeriksaan',
      tanggal: tanggal ?? DateTime(2026, 12, 25),
    );
  }

  Future<JadwalPerawatan> jadwalTersimpan() async =>
      (await fake.getAllJadwal()).single;

  List<String> nama(List<KotakKunjungan> daftar) =>
      daftar.map((KotakKunjungan k) => k.nama).toList();

  test('18. edit berhasil: status dan catatan tetap', () async {
    final KotakKunjungan kotak =
        await siapkan('Leo', selesai: true, catatan: 'Sehat');

    expect(await edit(kotak, tanggal: DateTime(2026, 1, 1)), isTrue);

    final JadwalPerawatan j = await jadwalTersimpan();
    expect(j.jenisPerawatan, 'Pemeriksaan');
    expect(j.tanggal, DateTime(2026, 1, 1));
    expect(j.selesai, isTrue);
    expect(j.catatan, 'Sehat');
    expect(vm.daftarKotak.single.nama, 'Leo Baru');
  });

  test('19. edit tidak valid: data lama utuh', () async {
    final KotakKunjungan kotak = await siapkan('Leo');

    expect(await edit(kotak, nama: ''), isFalse);
    expect(vm.galatBidang.containsKey(BidangForm.nama), isTrue);
    expect((await fake.getAllHewan()).single.nama, 'Leo');
  });

  test('20. edit gagal disimpan: data hewan di-rollback', () async {
    final KotakKunjungan kotak = await siapkan('Leo');
    fake.gagalUpdateJadwal = true;

    expect(await edit(kotak), isFalse);
    expect(vm.hasilSimpan, HasilSimpan.gagal);
    expect((await fake.getAllHewan()).single.nama, 'Leo');
  });

  test('21. centang bolak-balik: catatan tetap, posisi berubah', () async {
    await siapkan('A');
    final KotakKunjungan b = await siapkan('B', catatan: 'Sehat');
    expect(nama(vm.daftarKotak), <String>['B', 'A']);

    await vm.ubahSelesai(b);
    expect(nama(vm.daftarKotak), <String>['A', 'B']);

    await vm.ubahSelesai(vm.daftarKotak.last);
    expect(nama(vm.daftarKotak), <String>['B', 'A']);
    expect(vm.daftarKotak.first.catatan, 'Sehat');
  });

  test('22. centang gagal: muncul pesan, status tidak berubah', () async {
    final KotakKunjungan kotak = await siapkan('Leo');
    fake.gagalUpdateJadwal = true;

    expect(await vm.ubahSelesai(kotak), isFalse);
    expect(vm.pesanGalatAksi, isNotNull);
    expect(vm.daftarKotak.single.selesai, isFalse);
  });
}