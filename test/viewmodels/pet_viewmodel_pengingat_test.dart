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

  List<String> namaBelum() =>
      vm.jadwalBelumSelesai.map((KotakKunjungan k) => k.nama).toList();

  setUp(() {
    fake = FakeSelektif();
    vm = PetViewModel(jenisRepo: fake, hewanRepo: fake, jadwalRepo: fake);
  });

  tearDown(() {
    vm.dispose();
  });

  test('tanpa data: daftar pengingat kosong', () async {
    await vm.muatData();

    expect(vm.jadwalBelumSelesai, isEmpty);
  });

  test('semua yang belum selesai ikut, yang selesai tidak', () async {
    await isi('A', DateTime(2026, 12, 20));
    await isi('B', DateTime(2026, 12, 21));
    await isi('C', DateTime(2026, 12, 22), selesai: true);
    await vm.muatData();

    expect(namaBelum(), <String>['A', 'B']);
  });

  test('terurut: tanggal paling awal di atas', () async {
    await isi('Jauh', DateTime(2026, 12, 30));
    await isi('Dekat', DateTime(2026, 12, 15));
    await isi('Tengah', DateTime(2026, 12, 20));
    await vm.muatData();

    expect(namaBelum(), <String>['Dekat', 'Tengah', 'Jauh']);
  });

  test('tanggal sama: yang dibuat lebih dulu di atas', () async {
    await isi('Pertama', DateTime(2026, 12, 20));
    await isi('Kedua', DateTime(2026, 12, 20));
    await vm.muatData();

    expect(namaBelum(), <String>['Pertama', 'Kedua']);
  });

  test('ikut berubah setelah dicentang dan setelah dihapus', () async {
    await isi('A', DateTime(2026, 12, 20));
    await isi('B', DateTime(2026, 12, 25));
    await vm.muatData();

    await vm.ubahSelesai(
      vm.daftarKotak.firstWhere((KotakKunjungan k) => k.nama == 'A'),
    );
    expect(namaBelum(), <String>['B']);

    await vm.hapus(
      vm.daftarKotak.firstWhere((KotakKunjungan k) => k.nama == 'B'),
    );
    expect(namaBelum(), isEmpty);
  });
}