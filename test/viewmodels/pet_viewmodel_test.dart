import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/data/repositories/fake_repository.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';

void main() {
  late FakeRepository fake;
  late PetViewModel vm;

  PetViewModel buatViewModel() {
    return PetViewModel(jenisRepo: fake, hewanRepo: fake, jadwalRepo: fake);
  }

  // Isi data lewat fake langsung (bukan lewat ViewModel). Mengembalikan id jadwal.
  Future<int> isiKunjungan(String nama, {bool selesai = false}) async {
    final int idHewan = await fake.insertHewan(
      Hewan(idJenis: 4, nama: nama, usiaBulan: 15, jenisKelamin: 'Jantan'),
    );
    return fake.insertJadwal(
      JadwalPerawatan(
        idHewan: idHewan,
        jenisPerawatan: 'Vaksinasi',
        tanggal: DateTime(2026, 1, 5),
        selesai: selesai,
      ),
    );
  }

  setUp(() {
    fake = FakeRepository();
    vm = buatViewModel();
  });

  tearDown(() {
    vm.dispose();
  });

  test('state awal: belum memuat apa pun', () {
    expect(vm.statusLayar, StatusLayar.awal);
    expect(vm.daftarKotak, isEmpty);
    expect(vm.daftarJenis, isEmpty);
    expect(vm.galatBidang, isEmpty);
    expect(vm.sedangMenyimpan, isFalse);
    expect(vm.hasilSimpan, HasilSimpan.belum);
    expect(vm.pesanGagalSimpan, isNull);
    expect(vm.pesanGalatAksi, isNull);
    expect(vm.pesanGalatMuat, isNull);
    expect(vm.kotakTerpilih, isNull);
  });

  group('muatData', () {
    test('data kosong: status kosong, tapi daftar jenis tetap terisi', () async {
      await vm.muatData();

      expect(vm.statusLayar, StatusLayar.kosong);
      expect(vm.daftarKotak, isEmpty);
      expect(vm.daftarJenis.length, 6);
      expect(vm.pesanGalatMuat, isNull);
    });

    test('ada data: status sukses, kotak tersambung dan terurut', () async {
      await isiKunjungan('Selesai Lama', selesai: true);
      await isiKunjungan('Belum Baru');

      await vm.muatData();

      expect(vm.statusLayar, StatusLayar.sukses);
      expect(vm.daftarKotak.length, 2);
      expect(vm.daftarKotak.first.nama, 'Belum Baru'); // belum di atas
      expect(vm.daftarKotak.first.namaJenis, 'Kucing');
      expect(vm.daftarKotak.last.nama, 'Selesai Lama');
    });

    test('repository gagal: status galat dan pesan terisi', () async {
      fake.simulasiError = true;

      await vm.muatData();

      expect(vm.statusLayar, StatusLayar.galat);
      expect(vm.pesanGalatMuat, 'Data gagal dimuat. Coba lagi.');
      expect(vm.daftarKotak, isEmpty);
    });

    test('Coba lagi setelah gagal: pulih dan pesan galat hilang', () async {
      await isiKunjungan('Leo');
      fake.simulasiError = true;
      await vm.muatData();
      expect(vm.statusLayar, StatusLayar.galat);

      fake.simulasiError = false;
      await vm.muatData();

      expect(vm.statusLayar, StatusLayar.sukses);
      expect(vm.pesanGalatMuat, isNull);
      expect(vm.daftarKotak.length, 1);
    });

    test('View diberi tahu: memuat dulu, baru hasil akhirnya', () async {
      final List<StatusLayar> riwayat = <StatusLayar>[];
      vm.addListener(() => riwayat.add(vm.statusLayar));

      await vm.muatData();

      expect(riwayat, <StatusLayar>[StatusLayar.memuat, StatusLayar.kosong]);
    });

    test('ViewModel ditutup saat memuat: tidak error', () async {
      final PetViewModel sementara = buatViewModel();
      final Future<void> proses = sementara.muatData();
      sementara.dispose();

      await proses; // kalau penjaga _dibuang hilang, baris ini melempar error
    });
  });

  group('kotakTerpilih', () {
    test('pilihKotak mengisi kotakTerpilih dan memberi tahu View', () async {
      await isiKunjungan('Leo');
      await vm.muatData();

      int jumlahNotifikasi = 0;
      vm.addListener(() => jumlahNotifikasi++);
      vm.pilihKotak(vm.daftarKotak.first);

      expect(vm.kotakTerpilih?.nama, 'Leo');
      expect(jumlahNotifikasi, 1);
    });

    test('setelah data dimuat ulang, kotak terpilih ikut data terbaru', () async {
      final int idJadwal = await isiKunjungan('Leo');
      await vm.muatData();
      vm.pilihKotak(vm.daftarKotak.first);
      expect(vm.kotakTerpilih?.selesai, isFalse);

      final JadwalPerawatan lama = (await fake.getAllJadwal()).first;
      await fake.updateJadwal(JadwalPerawatan(
        idJadwal: idJadwal,
        idHewan: lama.idHewan,
        jenisPerawatan: lama.jenisPerawatan,
        tanggal: lama.tanggal,
        selesai: true,
      ));
      await vm.muatData();

      expect(vm.kotakTerpilih?.selesai, isTrue);
    });

    test('kotak terpilih yang sudah terhapus jadi null setelah dimuat ulang', () async {
      await isiKunjungan('Leo');
      await vm.muatData();
      final KotakKunjungan kotak = vm.daftarKotak.first;
      vm.pilihKotak(kotak);

      await fake.deleteHewan(kotak.idHewan);
      await vm.muatData();

      expect(vm.kotakTerpilih, isNull);
      expect(vm.statusLayar, StatusLayar.kosong);
    });
  });

  test('bersihkanPesanAksi tanpa pesan tidak memberi tahu View', () {
    int jumlahNotifikasi = 0;
    vm.addListener(() => jumlahNotifikasi++);

    vm.bersihkanPesanAksi();

    expect(jumlahNotifikasi, 0);
  });

  test('bukaForm memberi tahu View dan mengosongkan sisa form sebelumnya', () {
    int jumlahNotifikasi = 0;
    vm.addListener(() => jumlahNotifikasi++);

    vm.bukaForm();

    expect(vm.galatBidang, isEmpty);
    expect(vm.hasilSimpan, HasilSimpan.belum);
    expect(vm.pesanGagalSimpan, isNull);
    expect(jumlahNotifikasi, 1);
  });
}
