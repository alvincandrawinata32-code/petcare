import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/viewmodels/validasi_pet.dart';

void main() {
  // "Hari ini" kita kunci supaya hasil test selalu sama. Sengaja ada jamnya.
  final DateTime hariIni = DateTime(2026, 12, 13, 15, 30);

  // Pembantu: isi semua kolom dengan data VALID, lalu tiap test cuma ngubah 1 kolom.
  Map<BidangForm, String> cek({
    String nama = 'Leo',
    int? idJenis = 4,
    String? jenisKelamin = 'Jantan',
    String usia = '12',
    String berat = '',
    String jenisPerawatan = 'Vaksinasi',
    DateTime? tanggal,
    bool cekMasaLalu = true,
    bool tanggalNull = false,
  }) {
    return ValidasiPet.validasiForm(
      nama: nama,
      idJenis: idJenis,
      jenisKelamin: jenisKelamin,
      usiaTeks: usia,
      beratTeks: berat,
      jenisPerawatan: jenisPerawatan,
      tanggal: tanggalNull ? null : (tanggal ?? DateTime(2026, 12, 20)),
      hariIni: hariIni,
      cekTanggalMasaLalu: cekMasaLalu,
    );
  }

  test('data valid semua: tidak ada error', () {
    expect(cek(), isEmpty);
  });

  group('usia', () {
    test('1 dan 240 lolos', () {
      expect(cek(usia: '1'), isEmpty);
      expect(cek(usia: '240'), isEmpty);
    });

    test('0 dan 241 ditolak', () {
      expect(cek(usia: '0')[BidangForm.usia], 'Usia harus 1-240 bulan');
      expect(cek(usia: '241')[BidangForm.usia], 'Usia harus 1-240 bulan');
    });

    test('negatif, desimal, huruf, kosong ditolak', () {
      for (final String masukan in <String>['-1', '1.5', 'abc', '', '  ']) {
        expect(cek(usia: masukan).containsKey(BidangForm.usia), isTrue,
            reason: 'usia "$masukan" harusnya ditolak');
      }
    });
  });

  group('nama', () {
    test('kosong dan spasi doang ditolak', () {
      expect(cek(nama: '')[BidangForm.nama], 'Nama wajib diisi');
      expect(cek(nama: '   ')[BidangForm.nama], 'Nama wajib diisi');
    });

    test('terisi lolos', () {
      expect(cek(nama: 'Leo').containsKey(BidangForm.nama), isFalse);
    });
  });

  group('jenis dan jenis kelamin', () {
    test('jenis belum dipilih ditolak', () {
      expect(cek(idJenis: null)[BidangForm.jenis], 'Pilih jenis hewan');
    });

    test('jenis kelamin belum dipilih atau tidak dikenal ditolak', () {
      expect(cek(jenisKelamin: null)[BidangForm.jenisKelamin], 'Pilih jenis kelamin');
      expect(cek(jenisKelamin: 'Lainnya')[BidangForm.jenisKelamin], 'Pilih jenis kelamin');
    });
  });

  group('berat', () {
    test('kosong dan spasi doang lolos (opsional)', () {
      expect(cek(berat: ''), isEmpty);
      expect(cek(berat: '   '), isEmpty);
    });

    test('0 dan negatif ditolak', () {
      expect(cek(berat: '0')[BidangForm.berat], 'Berat harus lebih dari 0');
      expect(cek(berat: '-3')[BidangForm.berat], 'Berat harus lebih dari 0');
    });

    test('2.5 dan 2,5 lolos', () {
      expect(cek(berat: '2.5'), isEmpty);
      expect(cek(berat: '2,5'), isEmpty);
    });

    test('huruf ditolak', () {
      expect(cek(berat: 'abc')[BidangForm.berat], 'Berat harus lebih dari 0');
    });
  });

  test('jenis perawatan kosong ditolak', () {
    expect(cek(jenisPerawatan: '')[BidangForm.jenisPerawatan], 'Jenis perawatan wajib diisi');
    expect(cek(jenisPerawatan: '  ')[BidangForm.jenisPerawatan], 'Jenis perawatan wajib diisi');
  });

  group('tanggal saat Tambah', () {
    test('kemarin ditolak', () {
      expect(cek(tanggal: DateTime(2026, 12, 12))[BidangForm.tanggal],
          'Tanggal tidak boleh masa lalu');
    });

    test('hari ini lolos walau jamnya sudah lewat', () {
      expect(cek(tanggal: DateTime(2026, 12, 13, 8, 0)), isEmpty);
    });

    test('besok lolos', () {
      expect(cek(tanggal: DateTime(2026, 12, 14)), isEmpty);
    });

    test('kosong ditolak', () {
      expect(cek(tanggalNull: true)[BidangForm.tanggal], 'Tanggal wajib diisi');
    });
  });

  test('tanggal saat Edit: masa lalu tidak dicek', () {
    expect(cek(tanggal: DateTime(2026, 1, 1), cekMasaLalu: false), isEmpty);
  });

  test('semua error dikumpulkan sekaligus, bukan berhenti di yang pertama', () {
    final Map<BidangForm, String> galat = cek(
      nama: '',
      idJenis: null,
      jenisKelamin: null,
      usia: '',
      jenisPerawatan: '',
      tanggalNull: true,
    );
    expect(galat.length, 6); // berat opsional, jadi 6 dari 7 kolom
  });

  group('teksUsia', () {
    const Map<int, String> kasus = <int, String>{
      1: '1 bulan',
      5: '5 bulan',
      11: '11 bulan',
      12: '1 tahun',
      13: '1 tahun 1 bulan',
      15: '1 tahun 3 bulan',
      23: '1 tahun 11 bulan',
      24: '2 tahun',
      240: '20 tahun',
    };

    kasus.forEach((int bulan, String harapan) {
      test('$bulan bulan -> "$harapan"', () {
        expect(ValidasiPet.teksUsia(bulan), harapan);
      });
    });
  });
}