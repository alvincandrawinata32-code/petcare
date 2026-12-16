import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/models/hewan.dart';
import 'package:petcare/models/jadwal_perawatan.dart';
import 'package:petcare/models/jenis_hewan.dart';
import 'package:petcare/viewmodels/kotak_kunjungan.dart';
import 'package:petcare/viewmodels/penyusun_kotak.dart';

void main() {
  const List<JenisHewan> jenis = <JenisHewan>[
    JenisHewan(idJenis: 4, namaJenis: 'Kucing'),
  ];

  Hewan hewan(int id) => Hewan(
        idHewan: id,
        idJenis: 4,
        nama: 'Hewan $id',
        usiaBulan: 15,
        jenisKelamin: 'Jantan',
      );

  JadwalPerawatan jadwal(int id, int idHewan, {bool selesai = false}) =>
      JadwalPerawatan(
        idJadwal: id,
        idHewan: idHewan,
        jenisPerawatan: 'Vaksinasi',
        tanggal: DateTime(2026, 1, 5),
        selesai: selesai,
      );

  test('7. hewan, jenis, dan jadwal tergabung jadi satu kotak', () {
    final KotakKunjungan k = PenyusunKotak.sambung(
      daftarHewan: <Hewan>[hewan(1)],
      daftarJadwal: <JadwalPerawatan>[jadwal(10, 1)],
      daftarJenis: jenis,
    ).single;

    expect(k.idJadwal, 10);
    expect(k.nama, 'Hewan 1');
    expect(k.namaJenis, 'Kucing');
    expect(k.teksUsia, '1 tahun 3 bulan');
    expect(k.tanggal, '2026-01-05');
  });

  test('8. data yatim dilewati tanpa crash', () {
    final List<KotakKunjungan> hasil = PenyusunKotak.sambung(
      daftarHewan: <Hewan>[hewan(1), hewan(2)],
      daftarJadwal: <JadwalPerawatan>[jadwal(10, 1), jadwal(11, 99)],
      daftarJenis: jenis,
    );

    expect(hasil.single.idJadwal, 10);
  });

  test('9. belum selesai di atas, selesai di bawah, id terbesar dulu', () {
    final List<KotakKunjungan> hasil = PenyusunKotak.sambung(
      daftarHewan: <Hewan>[hewan(1)],
      daftarJadwal: <JadwalPerawatan>[
        jadwal(1, 1, selesai: true),
        jadwal(4, 1),
        jadwal(3, 1, selesai: true),
        jadwal(5, 1),
      ],
      daftarJenis: jenis,
    );

    expect(hasil.map((KotakKunjungan k) => k.idJadwal).toList(),
        <int>[5, 4, 3, 1]);
  });
}