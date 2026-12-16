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

  List<String> nama(List<KotakKunjungan> daftar) =>
      daftar.map((KotakKunjungan k) => k.nama).toList();

  test('27. hitungan belum dan selesai ikut berubah', () async {
    await siapkan('A');
    final KotakKunjungan b = await siapkan('B');
    expect(vm.jumlahBelum, 2);
    expect(vm.jumlahSelesai, 0);

    await vm.ubahSelesai(b);
    expect(vm.jumlahBelum, 1);
    expect(vm.jumlahSelesai, 1);
  });

  test('28. pengingat: hanya yang belum, tanggal terdekat di atas', () async {
    await siapkan('Jauh', tanggal: DateTime(2026, 12, 30));
    await siapkan('Selesai', tanggal: DateTime(2026, 12, 1), selesai: true);
    await siapkan('Dekat', tanggal: DateTime(2026, 12, 15));

    expect(nama(vm.jadwalBelumSelesai), <String>['Dekat', 'Jauh']);
  });

  test('29. pengingat tanggal sama: yang dibuat lebih dulu di atas', () async {
    await siapkan('Pertama');
    await siapkan('Kedua');

    expect(nama(vm.jadwalBelumSelesai), <String>['Pertama', 'Kedua']);
  });
}