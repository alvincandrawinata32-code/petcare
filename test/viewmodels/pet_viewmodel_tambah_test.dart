import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/data/repositories/fake_repository.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';
import 'package:petcare/viewmodels/validasi_pet.dart';

// Fake yang bisa dipaksa gagal di titik tertentu saja
// (FakeRepository bawaan cuma punya satu saklar "semua gagal").
class FakeSelektif extends FakeRepository {
  bool gagalInsertJadwal = false;
  bool gagalDeleteHewan = false;

  @override
  Future<int> insertJadwal(JadwalPerawatan jadwal) async {
    if (gagalInsertJadwal) throw Exception('insertJadwal dipaksa gagal');
    return super.insertJadwal(jadwal);
  }

  @override
  Future<void> deleteHewan(int idHewan) async {
    if (gagalDeleteHewan) throw Exception('deleteHewan dipaksa gagal');
    return super.deleteHewan(idHewan);
  }
}

void main() {
  // "Hari ini" dikunci, sengaja ada jamnya.
  final DateTime hariIni = DateTime(2026, 12, 13, 15, 30);

  late FakeSelektif fake;
  late PetViewModel vm;

  // Pembantu: isi form dengan data VALID, tiap test cuma ngubah yang perlu.
  Future<bool> tambahValid({
    String nama = 'Leo',
    int? idJenis = 4,
    String? jenisKelamin = 'Jantan',
    String usia = '15',
    String ras = '',
    String berat = '',
    String deskripsi = '',
    String perawatan = 'Vaksinasi',
    DateTime? tanggal,
  }) {
    return vm.tambah(
      nama: nama,
      idJenis: idJenis,
      jenisKelamin: jenisKelamin,
      usiaTeks: usia,
      rasTeks: ras,
      beratTeks: berat,
      deskripsiTeks: deskripsi,
      jenisPerawatan: perawatan,
      tanggal: tanggal ?? DateTime(2026, 12, 20),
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

  group('tambah: berhasil', () {
    test('mengembalikan true, kotak muncul, status sukses', () async {
      final bool hasil = await tambahValid();

      expect(hasil, isTrue);
      expect(vm.hasilSimpan, HasilSimpan.berhasil);
      expect(vm.pesanGagalSimpan, isNull);
      expect(vm.sedangMenyimpan, isFalse);
      expect(vm.galatBidang, isEmpty);
      expect(vm.statusLayar, StatusLayar.sukses);
      expect(vm.daftarKotak.length, 1);
      expect(vm.daftarKotak.first.nama, 'Leo');
      expect(vm.daftarKotak.first.namaJenis, 'Kucing');
    });

    test('data tersimpan sudah dirapikan dan diubah ke tipe yang benar', () async {
      await tambahValid(
        nama: '  Leo ',
        ras: '   ',
        berat: '2,5',
        deskripsi: ' Bulu rontok ',
        tanggal: DateTime(2026, 12, 20, 9, 30),
      );

      final Hewan h = (await fake.getAllHewan()).single;
      expect(h.nama, 'Leo');
      expect(h.ras, isNull);
      expect(h.berat, 2.5);
      expect(h.usiaBulan, 15);
      expect(h.deskripsi, 'Bulu rontok');
      expect(h.jenisKelamin, 'Jantan');
      expect(h.idJenis, 4);

      final JadwalPerawatan j = (await fake.getAllJadwal()).single;
      expect(j.idHewan, h.idHewan);
      expect(j.jenisPerawatan, 'Vaksinasi');
      expect(j.tanggal, DateTime(2026, 12, 20)); // jam dibuang
      expect(j.catatan, isNull);
      expect(j.selesai, isFalse);
    });

    test('tanggal hari ini boleh walau jamnya sudah lewat', () async {
      expect(await tambahValid(tanggal: DateTime(2026, 12, 13, 8, 0)), isTrue);
    });

    test('loading menyala lalu mati, dan View diberi tahu', () async {
      final List<bool> riwayat = <bool>[];
      vm.addListener(() => riwayat.add(vm.sedangMenyimpan));

      await tambahValid();

      expect(riwayat.first, isTrue);
      expect(riwayat.last, isFalse);
    });

    test('error form sebelumnya dibersihkan saat simpan berhasil', () async {
      await tambahValid(nama: '');
      expect(vm.galatBidang.containsKey(BidangForm.nama), isTrue);

      await tambahValid();

      expect(vm.galatBidang, isEmpty);
    });

    test('tekan dua kali cepat: hanya tersimpan satu', () async {
      final Future<bool> pertama = tambahValid();
      final Future<bool> kedua = tambahValid();

      expect(await kedua, isFalse);
      expect(await pertama, isTrue);
      expect((await fake.getAllHewan()).length, 1);
    });
  });

  group('tambah: validasi gagal', () {
    test('false, error per kolom terisi, tidak ada data tersimpan', () async {
      final bool hasil = await tambahValid(nama: '', usia: '241');

      expect(hasil, isFalse);
      expect(vm.galatBidang[BidangForm.nama], 'Nama wajib diisi');
      expect(vm.galatBidang[BidangForm.usia], 'Usia harus 1-240 bulan');
      expect(vm.hasilSimpan, HasilSimpan.belum);
      expect(vm.sedangMenyimpan, isFalse);
      expect(await fake.getAllHewan(), isEmpty);
      expect(await fake.getAllJadwal(), isEmpty);
    });

    test('tanggal kemarin ditolak saat Tambah', () async {
      final bool hasil = await tambahValid(tanggal: DateTime(2026, 12, 12));

      expect(hasil, isFalse);
      expect(vm.galatBidang[BidangForm.tanggal], 'Tanggal tidak boleh masa lalu');
      expect(await fake.getAllHewan(), isEmpty);
    });

    test('form kosong semua: 6 kolom wajib kena error', () async {
      final bool hasil = await vm.tambah(
        nama: '',
        idJenis: null,
        jenisKelamin: null,
        usiaTeks: '',
        rasTeks: '',
        beratTeks: '',
        deskripsiTeks: '',
        jenisPerawatan: '',
        tanggal: null,
      );

      expect(hasil, isFalse);
      expect(vm.galatBidang.length, 6);
    });
  });

  group('tambah: gagal di repository', () {
    test('simpan hewan gagal: tidak ada yang tersimpan, pesan gagal terisi', () async {
      fake.simulasiError = true;

      final bool hasil = await tambahValid();

      expect(hasil, isFalse);
      expect(vm.hasilSimpan, HasilSimpan.gagal);
      expect(vm.pesanGagalSimpan, 'Data gagal disimpan. Coba lagi.');
      expect(vm.sedangMenyimpan, isFalse);

      fake.simulasiError = false;
      expect(await fake.getAllHewan(), isEmpty);
    });

    test('simpan jadwal gagal: hewan dibatalkan (rollback)', () async {
      fake.gagalInsertJadwal = true;

      final bool hasil = await tambahValid();

      expect(hasil, isFalse);
      expect(vm.hasilSimpan, HasilSimpan.gagal);
      expect(vm.pesanGagalSimpan, 'Data gagal disimpan. Coba lagi.');
      expect(vm.sedangMenyimpan, isFalse);
      expect(await fake.getAllHewan(), isEmpty); // hewan tidak tertinggal
      expect(await fake.getAllJadwal(), isEmpty);
      expect(vm.daftarKotak, isEmpty);
    });

    test('rollback ikut gagal: pesan khusus, hewan sisa tetap ada', () async {
      fake.gagalInsertJadwal = true;
      fake.gagalDeleteHewan = true;

      final bool hasil = await tambahValid();

      expect(hasil, isFalse);
      expect(vm.hasilSimpan, HasilSimpan.gagal);
      expect(vm.pesanGagalSimpan, contains('sisa data'));
      expect((await fake.getAllHewan()).length, 1);
    });

    test('setelah gagal, simpan ulang yang berhasil menghapus status gagal', () async {
      fake.gagalInsertJadwal = true;
      await tambahValid();
      expect(vm.hasilSimpan, HasilSimpan.gagal);

      fake.gagalInsertJadwal = false;
      final bool hasil = await tambahValid();

      expect(hasil, isTrue);
      expect(vm.hasilSimpan, HasilSimpan.berhasil);
      expect(vm.pesanGagalSimpan, isNull);
      expect((await fake.getAllHewan()).length, 1);
    });
  });
}