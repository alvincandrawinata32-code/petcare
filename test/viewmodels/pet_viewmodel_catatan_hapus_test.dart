import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';

import 'fake_selektif.dart';

void main() {
  final DateTime hariIni = DateTime(2026, 12, 13, 15, 30);

  late FakeSelektif fake;
  late PetViewModel vm;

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
    return vm.daftarKotak.firstWhere((KotakKunjungan k) => k.idHewan == idHewan);
  }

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

  group('editCatatan', () {
    test('kunjungan selesai: catatan tersimpan, yang lain tidak berubah', () async {
      final KotakKunjungan kotak = await siapkan('Leo', selesai: true);

      final bool hasil = await vm.editCatatan(kotak, 'Sehat, kontrol lagi bulan depan');

      expect(hasil, isTrue);
      final JadwalPerawatan j = (await fake.getAllJadwal()).single;
      expect(j.catatan, 'Sehat, kontrol lagi bulan depan');
      expect(j.selesai, isTrue);
      expect(j.jenisPerawatan, 'Vaksinasi');
      expect(j.tanggal, DateTime(2026, 12, 20));
      expect(vm.daftarKotak.single.catatan, 'Sehat, kontrol lagi bulan depan');
      expect(vm.pesanGalatAksi, isNull);
    });

    test('tanggal sudah lewat tetap boleh asal sudah selesai', () async {
      final KotakKunjungan kotak =
          await siapkan('Leo', selesai: true, tanggal: DateTime(2026, 1, 1));

      final bool hasil = await vm.editCatatan(kotak, 'Sudah ditangani');

      expect(hasil, isTrue);
      expect((await fake.getAllJadwal()).single.catatan, 'Sudah ditangani');
    });

    test('belum selesai: ditolak dan catatan tidak berubah', () async {
      final KotakKunjungan kotak = await siapkan('Leo');

      final bool hasil = await vm.editCatatan(kotak, 'Coba isi');

      expect(hasil, isFalse);
      expect(vm.pesanGalatAksi,
          'Catatan dokter hanya bisa diisi setelah kunjungan selesai.');
      expect((await fake.getAllJadwal()).single.catatan, isNull);
    });

    test('kotak di layar sudah basi: aturan dicek ke data terbaru', () async {
      final KotakKunjungan kotakBasi = await siapkan('Leo', selesai: true);
      await vm.ubahSelesai(kotakBasi); // sekarang di repository sudah "belum"

      final bool hasil = await vm.editCatatan(kotakBasi, 'Coba isi');

      expect(kotakBasi.selesai, isTrue); // kotak yang dipegang View masih lama
      expect(hasil, isFalse);
      expect((await fake.getAllJadwal()).single.catatan, isNull);
    });

    test('catatan kosong atau spasi doang menghapus catatan', () async {
      final KotakKunjungan kotak =
          await siapkan('Leo', selesai: true, catatan: 'Sehat');

      final bool hasil = await vm.editCatatan(kotak, '   ');

      expect(hasil, isTrue);
      expect((await fake.getAllJadwal()).single.catatan, isNull);
    });

    test('spasi di pinggir catatan dirapikan', () async {
      final KotakKunjungan kotak = await siapkan('Leo', selesai: true);

      await vm.editCatatan(kotak, '  Sehat  ');

      expect((await fake.getAllJadwal()).single.catatan, 'Sehat');
    });

    test('update gagal: false, pesan aksi terisi, catatan lama tetap', () async {
      final KotakKunjungan kotak =
          await siapkan('Leo', selesai: true, catatan: 'Lama');
      fake.gagalUpdateJadwal = true;

      final bool hasil = await vm.editCatatan(kotak, 'Baru');

      expect(hasil, isFalse);
      expect(vm.pesanGalatAksi, 'Catatan gagal disimpan. Coba lagi.');
      expect(vm.statusLayar, StatusLayar.sukses);
      expect((await fake.getAllJadwal()).single.catatan, 'Lama');
    });

    test('data sudah terhapus: pesan data tidak ditemukan', () async {
      final KotakKunjungan kotak = await siapkan('Leo', selesai: true);
      await fake.deleteHewan(kotak.idHewan);

      final bool hasil = await vm.editCatatan(kotak, 'Baru');

      expect(hasil, isFalse);
      expect(vm.pesanGalatAksi, 'Data tidak ditemukan. Muat ulang halaman.');
    });
  });

  group('hapus', () {
    test('berhasil: hewan dan jadwalnya hilang, layar jadi kosong', () async {
      final KotakKunjungan kotak = await siapkan('Leo');

      final bool hasil = await vm.hapus(kotak);

      expect(hasil, isTrue);
      expect(await fake.getAllHewan(), isEmpty);
      expect(await fake.getAllJadwal(), isEmpty); // ikut terhapus
      expect(vm.daftarKotak, isEmpty);
      expect(vm.statusLayar, StatusLayar.kosong);
      expect(vm.pesanGalatAksi, isNull);
    });

    test('hapus satu dari dua: yang lain tetap ada, status sukses', () async {
      await siapkan('A');
      final KotakKunjungan b = await siapkan('B');

      await vm.hapus(b);

      expect(vm.daftarKotak.map((KotakKunjungan k) => k.nama).toList(), <String>['A']);
      expect(vm.statusLayar, StatusLayar.sukses);
    });

    test('kotak terpilih yang dihapus jadi null', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      vm.pilihKotak(kotak);

      await vm.hapus(kotak);

      expect(vm.kotakTerpilih, isNull);
    });

    test('kotak terpilih lain tidak terganggu', () async {
      final KotakKunjungan a = await siapkan('A');
      final KotakKunjungan b = await siapkan('B');
      vm.pilihKotak(a);

      await vm.hapus(b);

      expect(vm.kotakTerpilih?.nama, 'A');
    });

    test('layar tidak berubah jadi loading', () async {
      await siapkan('A');
      final KotakKunjungan b = await siapkan('B');
      final List<StatusLayar> riwayat = <StatusLayar>[];
      vm.addListener(() => riwayat.add(vm.statusLayar));

      await vm.hapus(b);

      expect(riwayat, isNotEmpty);
      expect(riwayat, isNot(contains(StatusLayar.memuat)));
    });

    test('gagal: false, pesan aksi terisi, data dan daftar tetap', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      fake.gagalDeleteHewan = true;

      final bool hasil = await vm.hapus(kotak);

      expect(hasil, isFalse);
      expect(vm.pesanGalatAksi, 'Data gagal dihapus. Coba lagi.');
      expect(vm.statusLayar, StatusLayar.sukses);
      expect(vm.daftarKotak.length, 1);
      expect((await fake.getAllHewan()).length, 1);

      vm.bersihkanPesanAksi();
      expect(vm.pesanGalatAksi, isNull);
    });

    test('data sudah terhapus duluan: tetap true dan daftar disegarkan', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      await fake.deleteHewan(kotak.idHewan);

      final bool hasil = await vm.hapus(kotak);

      expect(hasil, isTrue);
      expect(vm.daftarKotak, isEmpty);
      expect(vm.statusLayar, StatusLayar.kosong);
    });

    test('terhapus tapi penyegaran daftar gagal: true dengan pesan peringatan', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      fake.gagalGetAllJenis = true;

      final bool hasil = await vm.hapus(kotak);

      expect(hasil, isTrue); // datanya memang sudah terhapus
      expect(await fake.getAllHewan(), isEmpty);
      expect(vm.pesanGalatAksi, contains('daftar gagal diperbarui'));
    });
  });
}