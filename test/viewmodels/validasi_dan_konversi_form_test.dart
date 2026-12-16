import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/viewmodels/konversi_form.dart';
import 'package:petcare/viewmodels/validasi_pet.dart';

void main() {
  // "Hari ini" dikunci supaya hasil test selalu sama.
  final DateTime hariIni = DateTime(2026, 12, 13, 15, 30);

  Map<BidangForm, String> cek({
    String nama = 'Leo',
    int? idJenis = 4,
    String? jenisKelamin = 'Jantan',
    String usia = '12',
    String berat = '',
    String perawatan = 'Vaksinasi',
    DateTime? tanggal,
    bool cekMasaLalu = true,
  }) {
    return ValidasiPet.validasiForm(
      nama: nama,
      idJenis: idJenis,
      jenisKelamin: jenisKelamin,
      usiaTeks: usia,
      beratTeks: berat,
      jenisPerawatan: perawatan,
      tanggal: tanggal ?? DateTime(2026, 12, 20),
      hariIni: hariIni,
      cekTanggalMasaLalu: cekMasaLalu,
    );
  }

  test('1. data valid lolos, form kosong kena semua error', () {
    expect(cek(), isEmpty);

    final Map<BidangForm, String> galat = ValidasiPet.validasiForm(
      nama: '  ',
      idJenis: null,
      jenisKelamin: null,
      usiaTeks: '',
      beratTeks: '',
      jenisPerawatan: '',
      tanggal: null,
      hariIni: hariIni,
      cekTanggalMasaLalu: true,
    );
    expect(galat.length, 6); // berat opsional
  });

  test('2. usia hanya boleh 1 sampai 240 bulan', () {
    expect(cek(usia: '1'), isEmpty);
    expect(cek(usia: '240'), isEmpty);
    for (final String salah in <String>['0', '241', '-1', '1.5', 'abc']) {
      expect(cek(usia: salah).containsKey(BidangForm.usia), isTrue,
          reason: 'usia "$salah"');
    }
  });

  test('3. tanggal: Tambah menolak kemarin, Edit boleh masa lalu', () {
    final DateTime kemarin = DateTime(2026, 12, 12);

    expect(cek(tanggal: kemarin).containsKey(BidangForm.tanggal), isTrue);
    expect(cek(tanggal: DateTime(2026, 12, 13, 8)), isEmpty);
    expect(cek(tanggal: kemarin, cekMasaLalu: false), isEmpty);
  });

  test('4. teks usia: bulan, tahun, dan campuran', () {
    expect(ValidasiPet.teksUsia(5), '5 bulan');
    expect(ValidasiPet.teksUsia(24), '2 tahun');
    expect(ValidasiPet.teksUsia(15), '1 tahun 3 bulan');
  });

  test('5. berat: kosong jadi null, koma dan titik sama, salah ditolak', () {
    expect(KonversiForm.bacaBerat('  '), isNull);
    expect(KonversiForm.bacaBerat('2,5'), 2.5);
    expect(KonversiForm.bacaBerat('2.5'), 2.5);
    expect(cek(berat: '0').containsKey(BidangForm.berat), isTrue);
    expect(cek(berat: 'abc').containsKey(BidangForm.berat), isTrue);
  });

  test('6. tanggal disimpan lalu dibaca balik tetap sama', () {
    final String teks = KonversiForm.formatTanggal(DateTime(2026, 3, 9, 15));

    expect(teks, '2026-03-09');
    expect(KonversiForm.bacaTanggal(teks), DateTime(2026, 3, 9));
    expect(KonversiForm.bacaTanggal('bukan tanggal'), isNull);
  });
}