import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';

import 'fake_selektif.dart';

void main() {
  late FakeSelektif fake;
  late PetViewModel vm;

  Future<void> isi(String nama, DateTime tanggal, {bool selesai = false}) async {
    final int idHewan = await fake.insertHewan(Hewan(
      idJenis: 4,
      nama: nama,
      usiaBulan: 12,
      jenisKelamin: 'Jantan',
    ));
    await fake.insertJadwal(JadwalPerawatan(
      idHewan: idHewan,
      jenisPerawatan: 'Vaksinasi',
      tanggal: tanggal,
      selesai: selesai,
    ));
  }

  setUp(() {
    fake = FakeSelektif();
    vm = PetViewModel(jenisRepo: fake, hewanRepo: fake, jadwalRepo: fake);
  });

  tearDown(() {
    vm.dispose();
  });

  test('data kosong: 0, 0, dan tidak ada jadwal terdekat', () async {
    await vm.muatData();

    expect(vm.jumlahBelum, 0);
    expect(vm.jumlahSelesai, 0);
    expect(vm.jadwalTerdekat, isNull);
  });

  test('jumlah belum dan selesai dihitung terpisah', () async {
    await isi('A', DateTime(2026, 12, 20));
    await isi('B', DateTime(2026, 12, 21));
    await isi('C', DateTime(2026, 12, 22), selesai: true);
    await vm.muatData();

    expect(vm.jumlahBelum, 2);
    expect(vm.jumlahSelesai, 1);
  });

  test('jadwal terdekat: belum selesai dengan tanggal paling awal', () async {
    await isi('Jauh', DateTime(2026, 12, 30));
    await isi('Dekat', DateTime(2026, 12, 15));
    await isi('Tengah', DateTime(2026, 12, 20));
    await vm.muatData();

    expect(vm.jadwalTerdekat?.nama, 'Dekat');
  });

  test('yang sudah selesai diabaikan walau tanggalnya lebih awal', () async {
    await isi('SudahSelesai', DateTime(2026, 12, 1), selesai: true);
    await isi('Menunggu', DateTime(2026, 12, 25));
    await vm.muatData();

    expect(vm.jadwalTerdekat?.nama, 'Menunggu');
  });

  test('semua selesai: tidak ada jadwal terdekat', () async {
    await isi('A', DateTime(2026, 12, 20), selesai: true);
    await vm.muatData();

    expect(vm.jadwalTerdekat, isNull);
    expect(vm.jumlahBelum, 0);
    expect(vm.jumlahSelesai, 1);
  });

  test('belum selesai tapi tanggalnya sudah lewat tetap dihitung', () async {
    await isi('Terlewat', DateTime(2026, 1, 1));
    await isi('Akan Datang', DateTime(2026, 12, 20));
    await vm.muatData();

    expect(vm.jadwalTerdekat?.nama, 'Terlewat');
  });

  test('ikut berubah setelah ubahSelesai dan hapus', () async {
    await isi('A', DateTime(2026, 12, 20));
    await isi('B', DateTime(2026, 12, 25));
    await vm.muatData();
    final KotakKunjungan a =
        vm.daftarKotak.firstWhere((KotakKunjungan k) => k.nama == 'A');
    expect(vm.jadwalTerdekat?.nama, 'A');

    await vm.ubahSelesai(a);
    expect(vm.jadwalTerdekat?.nama, 'B');
    expect(vm.jumlahBelum, 1);
    expect(vm.jumlahSelesai, 1);

    final KotakKunjungan b =
        vm.daftarKotak.firstWhere((KotakKunjungan k) => k.nama == 'B');
    await vm.hapus(b);
    expect(vm.jadwalTerdekat, isNull);
    expect(vm.jumlahBelum, 0);
    expect(vm.jumlahSelesai, 1);
  });
}