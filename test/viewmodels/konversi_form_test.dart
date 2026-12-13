import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/viewmodels/konversi_form.dart';
import 'package:petcare/viewmodels/validasi_pet.dart';

void main() {
  group('bacaUsia', () {
    test('teks angka jadi int, spasi diabaikan', () {
      expect(KonversiForm.bacaUsia('12'), 12);
      expect(KonversiForm.bacaUsia(' 15 '), 15);
    });

    test('bukan angka melempar FormatException', () {
      expect(() => KonversiForm.bacaUsia('abc'), throwsFormatException);
    });
  });

  group('bacaBerat', () {
    test('kosong dan spasi doang jadi null', () {
      expect(KonversiForm.bacaBerat(''), isNull);
      expect(KonversiForm.bacaBerat('   '), isNull);
    });

    test('titik dan koma sama-sama dibaca sebagai desimal', () {
      expect(KonversiForm.bacaBerat('2.5'), 2.5);
      expect(KonversiForm.bacaBerat('2,5'), 2.5);
      expect(KonversiForm.bacaBerat(' 3 '), 3.0);
    });
  });

  group('teksOpsional', () {
    test('kosong dan spasi doang jadi null', () {
      expect(KonversiForm.teksOpsional(''), isNull);
      expect(KonversiForm.teksOpsional('   '), isNull);
    });

    test('teks terisi dirapikan spasinya', () {
      expect(KonversiForm.teksOpsional(' Persia '), 'Persia');
    });
  });

  group('tanggal', () {
    test('formatTanggal memberi nol di depan bulan dan hari', () {
      expect(KonversiForm.formatTanggal(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('formatTanggal membuang jam', () {
      expect(KonversiForm.formatTanggal(DateTime(2026, 12, 13, 15, 30)), '2026-12-13');
    });

    test('bacaTanggal membaca format database', () {
      expect(KonversiForm.bacaTanggal('2026-01-05'), DateTime(2026, 1, 5));
    });

    test('bacaTanggal: teks rusak atau kosong jadi null', () {
      expect(KonversiForm.bacaTanggal('bukan tanggal'), isNull);
      expect(KonversiForm.bacaTanggal(''), isNull);
    });

    test('format lalu baca balik menghasilkan tanggal yang sama', () {
      final DateTime asal = DateTime(2026, 3, 9);
      expect(KonversiForm.bacaTanggal(KonversiForm.formatTanggal(asal)), asal);
    });
  });

  test('berat yang lolos validasi selalu bisa dikonversi', () {
    for (final String berat in <String>['', '  ', '0.5', '2,5', '10']) {
      final Map<BidangForm, String> galat = ValidasiPet.validasiForm(
        nama: 'Leo',
        idJenis: 4,
        jenisKelamin: 'Jantan',
        usiaTeks: '12',
        beratTeks: berat,
        jenisPerawatan: 'Vaksinasi',
        tanggal: DateTime(2026, 12, 20),
        hariIni: DateTime(2026, 12, 13),
        cekTanggalMasaLalu: true,
      );
      expect(galat.containsKey(BidangForm.berat), isFalse, reason: 'berat "$berat"');
      expect(() => KonversiForm.bacaBerat(berat), returnsNormally, reason: 'berat "$berat"');
    }
  });
}