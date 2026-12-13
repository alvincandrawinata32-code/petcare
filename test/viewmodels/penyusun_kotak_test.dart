import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/viewmodels/penyusun_kotak.dart';

void main() {
  // Pembantu: bikin kotak dengan data seadanya, yang penting id dan status.
  KotakKunjungan kotak(int idJadwal, {required bool selesai}) {
    return KotakKunjungan(
      idJadwal: idJadwal,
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
      catatan: null,
      selesai: selesai,
    );
  }

  List<int> ids(List<KotakKunjungan> daftar) =>
      daftar.map((KotakKunjungan k) => k.idJadwal).toList();

  test('contoh dokumen: belum 5,4 lalu selesai 3,2,1', () {
    final List<KotakKunjungan> masukan = <KotakKunjungan>[
      kotak(1, selesai: true),
      kotak(4, selesai: false),
      kotak(2, selesai: true),
      kotak(5, selesai: false),
      kotak(3, selesai: true),
    ];
    expect(ids(PenyusunKotak.urutkan(masukan)), <int>[5, 4, 3, 2, 1]);
  });

  test('setelah satu kotak selesai diubah jadi belum, dia pindah ke grup atas', () {
    final List<KotakKunjungan> masukan = <KotakKunjungan>[
      kotak(5, selesai: false),
      kotak(4, selesai: false),
      kotak(3, selesai: true),
      kotak(2, selesai: false), // tadinya selesai, sekarang dibatalkan
      kotak(1, selesai: true),
    ];
    expect(ids(PenyusunKotak.urutkan(masukan)), <int>[5, 4, 2, 3, 1]);
  });

  test('semua belum: id terbesar di atas', () {
    final List<KotakKunjungan> masukan = <KotakKunjungan>[
      kotak(2, selesai: false),
      kotak(7, selesai: false),
      kotak(4, selesai: false),
    ];
    expect(ids(PenyusunKotak.urutkan(masukan)), <int>[7, 4, 2]);
  });

  test('daftar kosong menghasilkan daftar kosong', () {
    expect(PenyusunKotak.urutkan(<KotakKunjungan>[]), isEmpty);
  });

  test('daftar asli tidak berubah urutannya', () {
    final List<KotakKunjungan> masukan = <KotakKunjungan>[
      kotak(1, selesai: true),
      kotak(2, selesai: false),
    ];
    PenyusunKotak.urutkan(masukan);
    expect(ids(masukan), <int>[1, 2]);
  });
}