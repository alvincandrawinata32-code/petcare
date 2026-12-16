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

  test('10. muat data: kosong lalu terisi', () async {
    await vm.muatData();
    expect(vm.statusLayar, StatusLayar.kosong);
    expect(vm.daftarJenis, isNotEmpty);

    await siapkan('Leo');
    expect(vm.statusLayar, StatusLayar.sukses);
    expect(nama(vm.daftarKotak), <String>['Leo']);
  });

  test('11. muat data gagal lalu Coba lagi pulih', () async {
    fake.simulasiError = true;
    await vm.muatData();
    expect(vm.statusLayar, StatusLayar.galat);
    expect(vm.pesanGalatMuat, isNotNull);

    fake.simulasiError = false;
    await vm.muatData();
    expect(vm.statusLayar, StatusLayar.kosong);
    expect(vm.pesanGalatMuat, isNull);
  });

  test('12. kotak terpilih ikut data terbaru, null kalau terhapus', () async {
    final KotakKunjungan kotak = await siapkan('Leo');
    vm.pilihKotak(kotak);

    await vm.ubahSelesai(kotak);
    expect(vm.kotakTerpilih?.selesai, isTrue);

    await fake.deleteHewan(kotak.idHewan);
    await vm.muatData();
    expect(vm.kotakTerpilih, isNull);
  });
}