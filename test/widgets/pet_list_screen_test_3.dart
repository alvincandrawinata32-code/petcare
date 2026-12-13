import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/views/screens/dashboard_screens.dart';
import 'package:petcare/views/screens/daftar_hewan_screens.dart';
import 'package:petcare/views/screens/detail_hewan_screens.dart';
import 'package:petcare/views/screens/form_hewan_screens.dart';

void main() {
  testWidgets('1. Navigasi dari Dashboard ke Daftar Hewan', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));

    expect(find.text('Hewan Peliharaanku'), findsOneWidget);
    await tester.tap(find.text('Lihat Semua Peliharaan'));
    await tester.pumpAndSettle();

    expect(find.byType(DaftarHewanScreens), findsOneWidget);
    expect(find.text('Coco'), findsOneWidget);
  });

  testWidgets('2. Tap kartu hewan membuka halaman DetailHewanScreens', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DaftarHewanScreens()));

    await tester.tap(find.text('Coco'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailHewanScreens), findsOneWidget);
    expect(find.text('Jadwal & Catatan'), findsOneWidget);
  });

  testWidgets('3. Validasi Form Tambah muncul jika disimpan kosong', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: FormHewanScreens()));

    // Scroll ke bawah sampai tombol Simpan terlihat lalu tekan
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Data'));
    await tester.pumpAndSettle();

    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Pilih jenis hewan'), findsOneWidget);
  });

  testWidgets('4. Form Edit otomatis mengisi data hewan yang dipilih', (WidgetTester tester) async {
    const dummyEdit = KotakKunjungan(
      idJadwal: 1,
      idHewan: 1,
      idJenis: 1,
      namaJenis: 'Kucing',
      nama: 'Coco',
      ras: 'Persia',
      usiaBulan: 14,
      teksUsia: '1 tahun 2 bulan',
      jenisKelamin: 'Jantan',
      berat: 3.5,
      deskripsi: 'Bulu putih',
      jenisPerawatan: 'Vaksin Tahunan',
      tanggal: '2026-12-20',
      catatan: null,
      selesai: false,
    );

    await tester.pumpWidget(const MaterialApp(home: FormHewanScreens(kotakEdit: dummyEdit)));

    expect(find.text('Edit Hewan & Jadwal'), findsOneWidget);
    expect(find.text('Coco'), findsOneWidget);
    expect(find.text('Persia'), findsOneWidget);
  });

  testWidgets('5. Dialog Hapus muncul dan Batal tidak menghapus data', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DaftarHewanScreens()));

    // Tekan ikon hapus pada item pertama
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();

    expect(find.text('Hapus Jadwal & Hewan'), findsOneWidget);

    // Tekan Batal
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    // Data 'Coco' harus tetap ada di layar
    expect(find.text('Coco'), findsOneWidget);
  });
}
