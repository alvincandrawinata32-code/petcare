import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';

void main() {
  KotakKunjungan buat({required bool selesai, String? catatan}) {
    return KotakKunjungan(
      idJadwal: 1,
      idHewan: 1,
      idJenis: 4,
      namaJenis: 'Kucing',
      nama: 'Leo',
      ras: null,
      usiaBulan: 12,
      teksUsia: '1 tahun',
      jenisKelamin: 'Jantan',
      berat: null,
      deskripsi: null,
      jenisPerawatan: 'Vaksinasi',
      tanggal: '2026-12-20',
      catatan: catatan,
      selesai: selesai,
    );
  }

  test('belum selesai: catatan tidak bisa diakses dan tidak ditampilkan', () {
    final KotakKunjungan k = buat(selesai: false, catatan: 'Sehat');

    expect(k.bisaAksesCatatan, isFalse);
    expect(k.catatanTampil, isNull);
    expect(k.catatan, 'Sehat');
  });

  test('selesai dengan catatan: bisa diakses dan ditampilkan', () {
    final KotakKunjungan k = buat(selesai: true, catatan: 'Sehat');

    expect(k.bisaAksesCatatan, isTrue);
    expect(k.catatanTampil, 'Sehat');
  });

  test('selesai tanpa catatan atau spasi doang: tidak ditampilkan', () {
    expect(buat(selesai: true).catatanTampil, isNull);
    expect(buat(selesai: true, catatan: '   ').catatanTampil, isNull);
  });
}