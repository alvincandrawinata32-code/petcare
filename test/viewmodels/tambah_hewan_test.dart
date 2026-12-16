import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';
import 'package:petcare/viewmodels/validasi_pet.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';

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

  Future<bool> tambah({
    String nama = 'Leo',
    String usia = '15',
    String ras = '',
    String berat = '',
    DateTime? tanggal,
  }) {
    return vm.tambah(
      nama: nama,
      idJenis: 4,
      jenisKelamin: 'Jantan',
      usiaTeks: usia,
      rasTeks: ras,
      beratTeks: berat,
      deskripsiTeks: '',
      jenisPerawatan: 'Vaksinasi',
      tanggal: tanggal ?? DateTime(2026, 12, 20),
    );
  }

  Future<JadwalPerawatan> jadwalTersimpan() async =>
      (await fake.getAllJadwal()).single;

  List<String> nama(List<KotakKunjungan> daftar) =>
      daftar.map((KotakKunjungan k) => k.nama).toList();

  test('13. tambah berhasil dan data dirapikan', () async {
    expect(await tambah(nama: '  Leo ', ras: '   ', berat: '2,5'), isTrue);

    final Hewan h = (await fake.getAllHewan()).single;
    expect(h.nama, 'Leo');
    expect(h.ras, isNull);
    expect(h.berat, 2.5);
    expect((await jadwalTersimpan()).selesai, isFalse);
    expect(vm.hasilSimpan, HasilSimpan.berhasil);
    expect(nama(vm.daftarKotak), <String>['Leo']);
  });

  test('14. tambah tidak valid: tidak ada yang tersimpan', () async {
    final bool hasil = await tambah(nama: '', tanggal: DateTime(2026, 12, 12));

    expect(hasil, isFalse);
    expect(vm.galatBidang.containsKey(BidangForm.nama), isTrue);
    expect(vm.galatBidang.containsKey(BidangForm.tanggal), isTrue);
    expect(await fake.getAllHewan(), isEmpty);
  });

  test('15. jadwal gagal disimpan: hewan di-rollback', () async {
    fake.gagalInsertJadwal = true;

    expect(await tambah(), isFalse);
    expect(vm.hasilSimpan, HasilSimpan.gagal);
    expect(await fake.getAllHewan(), isEmpty);
  });

  test('16. rollback ikut gagal: pesan khusus', () async {
    fake.gagalInsertJadwal = true;
    fake.gagalDeleteHewan = true;

    expect(await tambah(), isFalse);
    expect(vm.pesanGagalSimpan, contains('sisa data'));
  });

  test('17. tekan simpan dua kali: tersimpan sekali', () async {
    final Future<bool> pertama = tambah();
    final Future<bool> kedua = tambah();

    expect(await kedua, isFalse);
    expect(await pertama, isTrue);
    expect((await fake.getAllHewan()).length, 1);
  });
}