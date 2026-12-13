import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/models/jenis_hewan.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/viewmodels/penyusun_kotak.dart';

void main() {
  const List<JenisHewan> jenis = <JenisHewan>[
    JenisHewan(idJenis: 4, namaJenis: 'Kucing'),
    JenisHewan(idJenis: 5, namaJenis: 'Anjing'),
  ];

  Hewan hewan(int id, {int idJenis = 4, int usiaBulan = 15}) {
    return Hewan(
      idHewan: id,
      idJenis: idJenis,
      nama: 'Hewan $id',
      ras: 'Persia',
      usiaBulan: usiaBulan,
      jenisKelamin: 'Jantan',
      berat: 3.5,
      deskripsi: 'Bulu rontok',
    );
  }

  JadwalPerawatan jadwal(int id, int idHewan, {bool selesai = false}) {
    return JadwalPerawatan(
      idJadwal: id,
      idHewan: idHewan,
      jenisPerawatan: 'Vaksinasi',
      tanggal: DateTime(2026, 1, 5),
      catatan: 'Sehat',
      selesai: selesai,
    );
  }

  List<int> ids(List<KotakKunjungan> daftar) =>
      daftar.map((KotakKunjungan k) => k.idJadwal).toList();

  test('satu jadwal jadi satu kotak dengan data hewan, jenis, dan jadwal tergabung', () {
    final List<KotakKunjungan> hasil = PenyusunKotak.sambung(
      daftarHewan: <Hewan>[hewan(1)],
      daftarJadwal: <JadwalPerawatan>[jadwal(10, 1, selesai: true)],
      daftarJenis: jenis,
    );

    expect(hasil.length, 1);
    final KotakKunjungan k = hasil.first;
    expect(k.idJadwal, 10);
    expect(k.idHewan, 1);
    expect(k.idJenis, 4);
    expect(k.namaJenis, 'Kucing');
    expect(k.nama, 'Hewan 1');
    expect(k.ras, 'Persia');
    expect(k.usiaBulan, 15);
    expect(k.teksUsia, '1 tahun 3 bulan');
    expect(k.jenisKelamin, 'Jantan');
    expect(k.berat, 3.5);
    expect(k.deskripsi, 'Bulu rontok');
    expect(k.jenisPerawatan, 'Vaksinasi');
    expect(k.tanggal, '2026-01-05');
    expect(k.catatan, 'Sehat');
    expect(k.selesai, isTrue);
  });

  test('jenis tidak ditemukan: namaJenis jadi "-"', () {
    final List<KotakKunjungan> hasil = PenyusunKotak.sambung(
      daftarHewan: <Hewan>[hewan(1, idJenis: 99)],
      daftarJadwal: <JadwalPerawatan>[jadwal(10, 1)],
      daftarJenis: jenis,
    );
    expect(hasil.first.namaJenis, '-');
  });

  test('jadwal yatim (hewannya tidak ada) dilewati tanpa crash', () {
    final List<KotakKunjungan> hasil = PenyusunKotak.sambung(
      daftarHewan: <Hewan>[hewan(1)],
      daftarJadwal: <JadwalPerawatan>[jadwal(10, 1), jadwal(11, 99)],
      daftarJenis: jenis,
    );
    expect(ids(hasil), <int>[10]);
  });

  test('hewan tanpa jadwal tidak jadi kotak', () {
    final List<KotakKunjungan> hasil = PenyusunKotak.sambung(
      daftarHewan: <Hewan>[hewan(1), hewan(2)],
      daftarJadwal: <JadwalPerawatan>[jadwal(10, 1)],
      daftarJenis: jenis,
    );
    expect(ids(hasil), <int>[10]);
  });

  test('hasil sudah terurut: belum di atas, selesai di bawah', () {
    final List<KotakKunjungan> hasil = PenyusunKotak.sambung(
      daftarHewan: <Hewan>[hewan(1), hewan(2), hewan(3)],
      daftarJadwal: <JadwalPerawatan>[
        jadwal(1, 1, selesai: true),
        jadwal(2, 2),
        jadwal(3, 3, selesai: true),
      ],
      daftarJenis: jenis,
    );
    expect(ids(hasil), <int>[2, 3, 1]);
  });

  test('semua daftar kosong menghasilkan daftar kosong', () {
    final List<KotakKunjungan> hasil = PenyusunKotak.sambung(
      daftarHewan: <Hewan>[],
      daftarJadwal: <JadwalPerawatan>[],
      daftarJenis: <JenisHewan>[],
    );
    expect(hasil, isEmpty);
  });
}