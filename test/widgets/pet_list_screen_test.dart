import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/data/repositories/fake_repository.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';
import 'package:petcare/views/screens/daftar_hewan_screens.dart';
import 'package:petcare/views/screens/dashboard_screens.dart';
import 'package:petcare/views/screens/detail_hewan_screens.dart';
import 'package:petcare/views/screens/form_hewan_screens.dart';

void main() {
  late FakeRepository fake;
  late PetViewModel vm;

  // Layar tidak memanggil muatData() sendiri (tugas main.dart),
  // jadi test yang memuat datanya sebelum layar dipasang.
  // Isi: Coco (belum selesai) dan Mochi (selesai). Jenis 4 = Kucing.
  Future<void> siapkanData() async {
    final int idCoco = await fake.insertHewan(const Hewan(
      idJenis: 4,
      nama: 'Coco',
      ras: 'Persia',
      usiaBulan: 14,
      jenisKelamin: 'Jantan',
      berat: 3.5,
      deskripsi: 'Bulu putih',
    ));
    await fake.insertJadwal(JadwalPerawatan(
      idHewan: idCoco,
      jenisPerawatan: 'Vaksin Tahunan',
      tanggal: DateTime(2026, 12, 20),
    ));

    final int idMochi = await fake.insertHewan(const Hewan(
      idJenis: 4,
      nama: 'Mochi',
      ras: 'Anggora',
      usiaBulan: 8,
      jenisKelamin: 'Betina',
    ));
    await fake.insertJadwal(JadwalPerawatan(
      idHewan: idMochi,
      jenisPerawatan: 'Grooming Jamur',
      tanggal: DateTime(2026, 12, 10),
      selesai: true,
    ));

    await vm.muatData();
  }

  Future<void> pasang(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(MaterialApp(home: home));
    await tester.pump(); // beri kesempatan callback setelah frame pertama
  }

  setUp(() {
    fake = FakeRepository();
    vm = PetViewModel(
      jenisRepo: fake,
      hewanRepo: fake,
      jadwalRepo: fake,
      jam: () => DateTime(2026, 12, 14),
    );
  });

  tearDown(() {
    vm.dispose();
  });

  group('Dashboard', () {
    testWidgets('1. Navigasi dari Dashboard ke Daftar Hewan', (tester) async {
      await siapkanData();
      await pasang(tester, DashboardScreen(viewModel: vm));

      expect(find.text('PetCare'), findsOneWidget);
      await tester.tap(find.text('Lihat Semua Peliharaan'));
      await tester.pumpAndSettle();

      expect(find.byType(DaftarHewanScreens), findsOneWidget);
      expect(find.text('Coco'), findsOneWidget);
    });

    
    testWidgets('2b. Pengingat menampilkan semua yang belum selesai',
        (tester) async {
      await siapkanData();
      final int idRoki = await fake.insertHewan(const Hewan(
        idJenis: 4,
        nama: 'Roki',
        usiaBulan: 12,
        jenisKelamin: 'Jantan',
      ));
      await fake.insertJadwal(JadwalPerawatan(
        idHewan: idRoki,
        jenisPerawatan: 'Cek Gigi',
        tanggal: DateTime(2026, 12, 22),
      ));
      await vm.muatData();
      await pasang(tester, DashboardScreen(viewModel: vm));

      expect(find.text('Coco'), findsOneWidget);
      expect(find.text('Roki'), findsOneWidget);
      expect(find.text('Mochi'), findsNothing);
    });

    testWidgets('2. Angka statistik dan pengingat berasal dari ViewModel',
        (tester) async {
      await siapkanData();
      await pasang(tester, DashboardScreen(viewModel: vm));

      expect(find.text('Belum Perawatan'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
      // 1 belum + 1 selesai -> dua kartu sama-sama menampilkan "1"
      expect(find.text('1'), findsNWidgets(2));
      expect(find.text('Belum ada jadwal pemeriksaan.'), findsNothing);
    });

    testWidgets('3. Tanpa data: teks kosong menggantikan kartu pengingat',
        (tester) async {
      await vm.muatData();
      await pasang(tester, DashboardScreen(viewModel: vm));

      expect(find.text('Belum ada jadwal pemeriksaan.'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(2));
    });
  });

  group('Daftar Hewan', () {
    testWidgets('4. Tap kartu: kotak dipilih di ViewModel, Detail terbuka',
        (tester) async {
      await siapkanData();
      await pasang(tester, DaftarHewanScreens(viewModel: vm));

      await tester.tap(find.text('Coco'));
      await tester.pumpAndSettle();

      expect(find.byType(DetailHewanScreens), findsOneWidget);
      expect(find.text('Jadwal & Catatan'), findsOneWidget);
      expect(vm.kotakTerpilih?.nama, 'Coco');
    });

    testWidgets('5. Dialog Hapus: Batal tidak menghapus data', (tester) async {
      await siapkanData();
      await pasang(tester, DaftarHewanScreens(viewModel: vm));

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      expect(find.text('Hapus Jadwal & Hewan'), findsOneWidget);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(find.text('Coco'), findsOneWidget);
      expect(vm.daftarKotak.length, 2);
    });

    testWidgets('6. Dialog Hapus: tombol Hapus benar-benar menghapus',
        (tester) async {
      await siapkanData();
      await pasang(tester, DaftarHewanScreens(viewModel: vm));

      // Coco di urutan pertama (belum selesai di atas)
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Coco'), findsNothing);
      expect(find.text('Mochi'), findsOneWidget);
      expect(find.text('Coco berhasil dihapus'), findsOneWidget);
      expect(vm.daftarKotak.length, 1);
    });

    testWidgets('7. Centang gagal: snackbar muncul lalu pesan dibersihkan',
        (tester) async {
      await siapkanData();
      await pasang(tester, DaftarHewanScreens(viewModel: vm));

      fake.simulasiError = true; // repository mulai gagal
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      expect(find.text('Status gagal diubah. Coba lagi.'), findsOneWidget);
      expect(vm.pesanGalatAksi, isNull);
    });

    testWidgets('8. Gagal memuat: tombol Coba lagi memanggil muatData',
        (tester) async {
      await siapkanData();
      fake.simulasiError = true;
      await vm.muatData();
      await pasang(tester, DaftarHewanScreens(viewModel: vm));

      expect(vm.statusLayar, StatusLayar.galat);
      expect(find.text('Data gagal dimuat. Coba lagi.'), findsOneWidget);

      fake.simulasiError = false;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(vm.statusLayar, StatusLayar.sukses);
      expect(find.text('Coco'), findsOneWidget);
    });

    testWidgets('9. Data kosong menampilkan teks kosong', (tester) async {
      await vm.muatData();
      await pasang(tester, DaftarHewanScreens(viewModel: vm));

      expect(find.text('Belum ada jadwal perawatan hewan.'), findsOneWidget);
    });
  });

  group('Detail Hewan', () {
    testWidgets('10. Detail ikut berubah setelah status selesai diubah',
        (tester) async {
      await siapkanData();
      vm.pilihKotak(vm.daftarKotak.first); // Coco
      await pasang(tester, DetailHewanScreens(viewModel: vm));

      expect(find.text('Status: Belum Selesai'), findsOneWidget);

      await vm.ubahSelesai(vm.kotakTerpilih!);
      await tester.pump();

      expect(find.text('Status: Selesai'), findsOneWidget);
    });

        testWidgets('11. Belum selesai: tombol Edit Catatan tidak ada',
        (tester) async {
      await siapkanData();
      vm.pilihKotak(vm.daftarKotak.first); // Coco, belum selesai
      await pasang(tester, DetailHewanScreens(viewModel: vm));

      expect(find.text('Edit Catatan'), findsNothing);
      expect(find.textContaining('setelah kunjungan selesai'), findsOneWidget);
    });

    testWidgets('11b. Setelah dicentang, tombol Edit Catatan muncul',
        (tester) async {
      await siapkanData();
      vm.pilihKotak(vm.daftarKotak.first);
      await pasang(tester, DetailHewanScreens(viewModel: vm));

      await vm.ubahSelesai(vm.kotakTerpilih!);
      await tester.pump();

      expect(find.text('Edit Catatan'), findsOneWidget);
      expect(find.text('Belum ada catatan dokter.'), findsOneWidget);
    });

    testWidgets('12. Catatan tersimpan dan langsung tampil di Detail',
        (tester) async {
      await siapkanData();
      vm.pilihKotak(vm.daftarKotak.last); // Mochi, sudah selesai
      await pasang(tester, DetailHewanScreens(viewModel: vm));

      await tester.tap(find.text('Edit Catatan'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Sudah sehat');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Catatan: Sudah sehat'), findsOneWidget);
      expect(find.text('Catatan diperbarui'), findsOneWidget);
    });
  });

  group('Form Hewan', () {
    testWidgets('13. Validasi Form Tambah (dari ViewModel) muncul jika kosong',
        (tester) async {
      await vm.muatData();
      await pasang(tester, FormHewanScreens(viewModel: vm));

      await tester.ensureVisible(find.text('Simpan Data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan Data'));
      await tester.pumpAndSettle();

      expect(find.text('Nama wajib diisi'), findsOneWidget);
      expect(find.text('Pilih jenis hewan'), findsOneWidget);
    });

    testWidgets('14. Dropdown jenis memakai daftar jenis dari ViewModel',
        (tester) async {
      await vm.muatData();
      await pasang(tester, FormHewanScreens(viewModel: vm));

      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();

      for (final String nama in <String>[
        'Ayam',
        'Sapi',
        'Kambing',
        'Kucing',
        'Anjing',
        'Bebek',
      ]) {
        expect(find.text(nama), findsOneWidget);
      }
      expect(find.text('Kelinci'), findsNothing); // data contoh lama
    });

    testWidgets('15. Form Edit otomatis mengisi data hewan yang dipilih',
        (tester) async {
      await siapkanData();
      await pasang(
        tester,
        FormHewanScreens(viewModel: vm, kotakEdit: vm.daftarKotak.first),
      );

      expect(find.text('Edit Hewan & Jadwal'), findsOneWidget);
      expect(find.text('Coco'), findsOneWidget);
      expect(find.text('Persia'), findsOneWidget);
      expect(find.text('Kucing'), findsOneWidget); // jenis 4 terpilih
    });

    testWidgets('16. Simpan Edit berhasil: layar tertutup, data berubah',
        (tester) async {
      // Layar test dibuat tinggi supaya seluruh formulir terlihat
      // dan tombol Simpan tidak perlu digulung.
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(800, 2000);
      addTearDown(tester.view.reset);

      await siapkanData();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FormHewanScreens(
                    viewModel: vm,
                    kotakEdit: vm.daftarKotak.first,
                  ),
                ),
              ),
              child: const Text('Buka form'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('Buka form'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Coco'),
        'Coco Baru',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(find.byType(FormHewanScreens), findsNothing);
      expect(find.text('Perubahan berhasil disimpan'), findsOneWidget);
      expect(vm.daftarKotak.any((k) => k.nama == 'Coco Baru'), isTrue);
    });
  });
}