import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';
import 'package:petcare/viewmodels/validasi_pet.dart';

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
  }) async {
    final int idHewan = await fake.insertHewan(Hewan(
      idJenis: 4,
      nama: nama,
      ras: 'Persia',
      usiaBulan: 15,
      jenisKelamin: 'Jantan',
      berat: 3.5,
      deskripsi: 'Bulu rontok',
    ));
    await fake.insertJadwal(JadwalPerawatan(
      idHewan: idHewan,
      jenisPerawatan: 'Vaksinasi',
      tanggal: DateTime(2026, 12, 20),
      catatan: catatan,
      selesai: selesai,
    ));
    await vm.muatData();
    return vm.daftarKotak.firstWhere((KotakKunjungan k) => k.idHewan == idHewan);
  }

  // Pembantu: isi form Edit dengan data VALID yang BEDA dari data awal.
  Future<bool> editValid(
    KotakKunjungan kotak, {
    String nama = 'Leo Baru',
    int? idJenis = 5,
    String? jenisKelamin = 'Betina',
    String usia = '30',
    String ras = '',
    String berat = '4',
    String deskripsi = 'Sudah sembuh',
    String perawatan = 'Pemeriksaan',
    DateTime? tanggal,
  }) {
    return vm.editSpesifikasi(
      kotak,
      nama: nama,
      idJenis: idJenis,
      jenisKelamin: jenisKelamin,
      usiaTeks: usia,
      rasTeks: ras,
      beratTeks: berat,
      deskripsiTeks: deskripsi,
      jenisPerawatan: perawatan,
      tanggal: tanggal ?? DateTime(2026, 12, 25),
    );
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

  group('editSpesifikasi: berhasil', () {
    test('hewan dan jadwal berubah, status selesai dan catatan tetap', () async {
      final KotakKunjungan kotak =
          await siapkan('Leo', selesai: true, catatan: 'Sehat');

      final bool hasil = await editValid(kotak);

      expect(hasil, isTrue);
      expect(vm.hasilSimpan, HasilSimpan.berhasil);
      expect(vm.pesanGagalSimpan, isNull);
      expect(vm.sedangMenyimpan, isFalse);

      final Hewan h = (await fake.getAllHewan()).single;
      expect(h.idHewan, kotak.idHewan);
      expect(h.nama, 'Leo Baru');
      expect(h.idJenis, 5);
      expect(h.jenisKelamin, 'Betina');
      expect(h.usiaBulan, 30);
      expect(h.ras, isNull);
      expect(h.berat, 4.0);
      expect(h.deskripsi, 'Sudah sembuh');

      final JadwalPerawatan j = (await fake.getAllJadwal()).single;
      expect(j.idJadwal, kotak.idJadwal);
      expect(j.jenisPerawatan, 'Pemeriksaan');
      expect(j.tanggal, DateTime(2026, 12, 25));
      expect(j.catatan, 'Sehat'); // tidak berubah
      expect(j.selesai, isTrue); // tidak berubah
    });

    test('daftar kotak ikut data baru', () async {
      final KotakKunjungan kotak = await siapkan('Leo');

      await editValid(kotak);

      expect(vm.daftarKotak.length, 1);
      expect(vm.daftarKotak.single.nama, 'Leo Baru');
      expect(vm.daftarKotak.single.namaJenis, 'Anjing');
      expect(vm.daftarKotak.single.teksUsia, '2 tahun 6 bulan');
      expect(vm.statusLayar, StatusLayar.sukses);
    });

    test('kotakTerpilih ikut data baru', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      vm.pilihKotak(kotak);

      await editValid(kotak);

      expect(vm.kotakTerpilih?.nama, 'Leo Baru');
    });

    test('tanggal masa lalu BOLEH saat Edit', () async {
      final KotakKunjungan kotak = await siapkan('Leo');

      final bool hasil = await editValid(kotak, tanggal: DateTime(2026, 1, 1));

      expect(hasil, isTrue);
      expect((await fake.getAllJadwal()).single.tanggal, DateTime(2026, 1, 1));
    });

    test('tekan dua kali cepat: yang kedua diabaikan', () async {
      final KotakKunjungan kotak = await siapkan('Leo');

      final Future<bool> pertama = editValid(kotak);
      final Future<bool> kedua = editValid(kotak);

      expect(await kedua, isFalse);
      expect(await pertama, isTrue);
    });
  });

  group('editSpesifikasi: validasi gagal', () {
    test('false, error per kolom terisi, data lama tidak tersentuh', () async {
      final KotakKunjungan kotak = await siapkan('Leo');

      final bool hasil = await editValid(kotak, nama: '', usia: '241');

      expect(hasil, isFalse);
      expect(vm.galatBidang[BidangForm.nama], 'Nama wajib diisi');
      expect(vm.galatBidang[BidangForm.usia], 'Usia harus 1-240 bulan');
      expect(vm.hasilSimpan, HasilSimpan.belum);
      expect(vm.sedangMenyimpan, isFalse);
      expect((await fake.getAllHewan()).single.nama, 'Leo');
    });
  });

  group('editSpesifikasi: gagal di repository', () {
    test('update hewan gagal: tidak ada yang berubah', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      fake.updateHewanGagalMulaiPanggilanKe = 1;

      final bool hasil = await editValid(kotak);

      expect(hasil, isFalse);
      expect(vm.hasilSimpan, HasilSimpan.gagal);
      expect(vm.pesanGagalSimpan, 'Perubahan gagal disimpan. Coba lagi.');
      expect(vm.sedangMenyimpan, isFalse);
      expect((await fake.getAllHewan()).single.nama, 'Leo');
      expect((await fake.getAllJadwal()).single.jenisPerawatan, 'Vaksinasi');
    });

    test('update jadwal gagal: data hewan dikembalikan (rollback)', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      fake.gagalUpdateJadwal = true;

      final bool hasil = await editValid(kotak);

      expect(hasil, isFalse);
      expect(vm.hasilSimpan, HasilSimpan.gagal);
      expect(vm.pesanGagalSimpan, 'Perubahan gagal disimpan. Coba lagi.');

      final Hewan h = (await fake.getAllHewan()).single;
      expect(h.nama, 'Leo'); // kembali ke nilai lama
      expect(h.idJenis, 4);
      expect(h.usiaBulan, 15);
      expect(h.jenisKelamin, 'Jantan');
      expect((await fake.getAllJadwal()).single.jenisPerawatan, 'Vaksinasi');
    });

    test('rollback ikut gagal: pesan khusus', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      fake.gagalUpdateJadwal = true;
      fake.updateHewanGagalMulaiPanggilanKe = 2; // update pertama lolos, pemulihan gagal

      final bool hasil = await editValid(kotak);

      expect(hasil, isFalse);
      expect(vm.hasilSimpan, HasilSimpan.gagal);
      expect(vm.pesanGagalSimpan, contains('dikembalikan'));
      expect((await fake.getAllHewan()).single.nama, 'Leo Baru'); // tertinggal
    });

    test('data sudah terhapus: pesan data tidak ditemukan', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      await fake.deleteHewan(kotak.idHewan);

      final bool hasil = await editValid(kotak);

      expect(hasil, isFalse);
      expect(vm.hasilSimpan, HasilSimpan.gagal);
      expect(vm.pesanGagalSimpan, 'Data tidak ditemukan. Muat ulang halaman.');
      expect(vm.sedangMenyimpan, isFalse);
    });
  });

  group('ubahSelesai', () {
    test('belum jadi selesai, catatan tidak berubah', () async {
      final KotakKunjungan kotak = await siapkan('Leo', catatan: 'Sehat');

      final bool hasil = await vm.ubahSelesai(kotak);

      expect(hasil, isTrue);
      final JadwalPerawatan j = (await fake.getAllJadwal()).single;
      expect(j.selesai, isTrue);
      expect(j.catatan, 'Sehat');
      expect(vm.daftarKotak.single.selesai, isTrue);
    });

    test('selesai jadi belum, catatan tetap ada', () async {
      final KotakKunjungan kotak =
          await siapkan('Leo', selesai: true, catatan: 'Sehat');

      await vm.ubahSelesai(kotak);

      final JadwalPerawatan j = (await fake.getAllJadwal()).single;
      expect(j.selesai, isFalse);
      expect(j.catatan, 'Sehat');
    });

    test('dua kali kembali ke nilai awal', () async {
      final KotakKunjungan kotak = await siapkan('Leo', catatan: 'Sehat');

      await vm.ubahSelesai(kotak);
      await vm.ubahSelesai(vm.daftarKotak.single);

      final JadwalPerawatan j = (await fake.getAllJadwal()).single;
      expect(j.selesai, isFalse);
      expect(j.catatan, 'Sehat');
    });

    test('kotak yang diselesaikan pindah ke bawah', () async {
      await siapkan('A');
      final KotakKunjungan b = await siapkan('B'); // id lebih besar, awalnya di atas
      expect(vm.daftarKotak.first.nama, 'B');

      await vm.ubahSelesai(b);

      expect(vm.daftarKotak.map((KotakKunjungan k) => k.nama).toList(),
          <String>['A', 'B']);
    });

    test('kotakTerpilih ikut berubah', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      vm.pilihKotak(kotak);

      await vm.ubahSelesai(kotak);

      expect(vm.kotakTerpilih?.selesai, isTrue);
    });

    test('layar tidak berubah jadi loading', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      final List<StatusLayar> riwayat = <StatusLayar>[];
      vm.addListener(() => riwayat.add(vm.statusLayar));

      await vm.ubahSelesai(kotak);

      expect(riwayat, isNotEmpty);
      expect(riwayat, isNot(contains(StatusLayar.memuat)));
      expect(vm.statusLayar, StatusLayar.sukses);
    });

    test('update gagal: false, pesan aksi terisi, daftar tetap tampil', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      fake.gagalUpdateJadwal = true;

      final bool hasil = await vm.ubahSelesai(kotak);

      expect(hasil, isFalse);
      expect(vm.pesanGalatAksi, 'Status gagal diubah. Coba lagi.');
      expect(vm.statusLayar, StatusLayar.sukses);
      expect(vm.daftarKotak.length, 1);
      expect(vm.daftarKotak.single.selesai, isFalse);

      vm.bersihkanPesanAksi();
      expect(vm.pesanGalatAksi, isNull);
    });

    test('data sudah terhapus: pesan data tidak ditemukan', () async {
      final KotakKunjungan kotak = await siapkan('Leo');
      await fake.deleteHewan(kotak.idHewan);

      final bool hasil = await vm.ubahSelesai(kotak);

      expect(hasil, isFalse);
      expect(vm.pesanGalatAksi, 'Data tidak ditemukan. Muat ulang halaman.');
    });
  });
}