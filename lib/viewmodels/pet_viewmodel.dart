// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';

import '../data/repositories/hewan_repository.dart';
import '../data/repositories/jadwal_repository.dart';
import '../data/repositories/jenis_repository.dart';
import '../models/hewan.dart';
import '../models/jadwal_perawatan.dart';
import '../models/jenis_hewan.dart';
import 'konversi_form.dart';
import 'kotak_kunjungan.dart';
import 'penyusun_kotak.dart';
import 'validasi_pet.dart';

// Kondisi layar daftar.
enum StatusLayar { awal, memuat, kosong, sukses, galat }

// Hasil terakhir dari simpan form (Tambah / Edit).
enum HasilSimpan { belum, berhasil, gagal }

class PetViewModel extends ChangeNotifier {
  PetViewModel({
    required JenisRepository jenisRepo,
    required HewanRepository hewanRepo,
    required JadwalRepository jadwalRepo,
    DateTime Function()? jam,
  })  : _jenisRepo = jenisRepo,
        _hewanRepo = hewanRepo,
        _jadwalRepo = jadwalRepo,
        _jam = jam ?? DateTime.now;

  final JenisRepository _jenisRepo;
  final HewanRepository _hewanRepo;
  final JadwalRepository _jadwalRepo;

  // Sumber "hari ini". Di aplikasi asli otomatis tanggal sekarang,
  // di test diisi tanggal tetap supaya hasilnya selalu sama.
  final DateTime Function() _jam;

  // ---- 9 state (+ 1 pelengkap). View cuma baca lewat getter di bawah. ----
  StatusLayar _statusLayar = StatusLayar.awal; // 1
  String? _pesanGalatMuat; // 2
  List<KotakKunjungan> _daftarKotak = const <KotakKunjungan>[]; // 3
  List<JenisHewan> _daftarJenis = const <JenisHewan>[]; // 4
  Map<BidangForm, String> _galatBidang = const <BidangForm, String>{}; // 5
  bool _sedangMenyimpan = false; // 6
  HasilSimpan _hasilSimpan = HasilSimpan.belum; // 7
  String? _pesanGagalSimpan; // 7b
  String? _pesanGalatAksi; // 8
  KotakKunjungan? _kotakTerpilih; // 9

  StatusLayar get statusLayar => _statusLayar;
  String? get pesanGalatMuat => _pesanGalatMuat;
  List<KotakKunjungan> get daftarKotak => _daftarKotak;
  List<JenisHewan> get daftarJenis => _daftarJenis;
  Map<BidangForm, String> get galatBidang => _galatBidang;
  bool get sedangMenyimpan => _sedangMenyimpan;
  HasilSimpan get hasilSimpan => _hasilSimpan;
  String? get pesanGagalSimpan => _pesanGagalSimpan;
  String? get pesanGalatAksi => _pesanGalatAksi;
  KotakKunjungan? get kotakTerpilih => _kotakTerpilih;

    // ---- Ringkasan untuk Dashboard (dihitung dari daftarKotak) ----
  int get jumlahBelum =>
      _daftarKotak.where((KotakKunjungan k) => !k.selesai).length;

  int get jumlahSelesai =>
      _daftarKotak.where((KotakKunjungan k) => k.selesai).length;

  // Kunjungan BELUM selesai dengan tanggal paling awal. null kalau tidak ada.
  // Yang tanggalnya sudah lewat tapi belum selesai tetap dihitung, karena
  // kita memang tidak punya status "terlewat". Tanggal berbentuk YYYY-MM-DD,
  // jadi membandingkannya sebagai teks sama dengan membandingkan tanggalnya.
  KotakKunjungan? get jadwalTerdekat {
    KotakKunjungan? terdekat;
    for (final KotakKunjungan k in _daftarKotak) {
      if (k.selesai) continue;
      if (terdekat == null || k.tanggal.compareTo(terdekat.tanggal) < 0) {
        terdekat = k;
      }
    }
    return terdekat;
  }

  
  // Semua kunjungan yang BELUM selesai, tanggal paling awal di atas.
  // Tanggal sama: id_jadwal lebih kecil (dibuat lebih dulu) di atas.
  List<KotakKunjungan> get jadwalBelumSelesai {
    final List<KotakKunjungan> hasil =
        _daftarKotak.where((KotakKunjungan k) => !k.selesai).toList();
    hasil.sort((KotakKunjungan a, KotakKunjungan b) {
      final int banding = a.tanggal.compareTo(b.tanggal);
      if (banding != 0) return banding;
      return a.idJadwal.compareTo(b.idJadwal);
    });
    return hasil;
  }

  // Operasi async bisa selesai setelah layar ditutup. Kalau ViewModel sudah
  // dibuang, memanggil notifyListeners() akan error, jadi dijaga.
  bool _dibuang = false;

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }

  void _beritahu() {
    if (_dibuang) return;
    notifyListeners();
  }

  // ---- Memuat data ----

  // Dipanggil saat layar awal dibuka dan saat tombol "Coba lagi" ditekan.
  Future<void> muatData() async {
    _statusLayar = StatusLayar.memuat;
    _pesanGalatMuat = null;
    _beritahu();

    try {
      await _ambilData();
    } catch (e) {
      debugPrint('Gagal memuat data: $e');
      _statusLayar = StatusLayar.galat;
      _pesanGalatMuat = 'Data gagal dimuat. Coba lagi.';
    }
    _beritahu();
  }

  // Mengambil tiga daftar dari repository, menyambungnya jadi kotak, lalu
  // menentukan status layar (kosong atau sukses). Tidak memberi tahu View,
  // pemanggilnya yang melakukan itu. Kalau gagal, melempar error.
  Future<void> _ambilData() async {
    final List<JenisHewan> jenis = await _jenisRepo.getAllJenis();
    final List<Hewan> hewan = await _hewanRepo.getAllHewan();
    final List<JadwalPerawatan> jadwal = await _jadwalRepo.getAllJadwal();

    _daftarJenis = jenis;
    _daftarKotak = PenyusunKotak.sambung(
      daftarHewan: hewan,
      daftarJadwal: jadwal,
      daftarJenis: jenis,
    );
    _statusLayar =
        _daftarKotak.isEmpty ? StatusLayar.kosong : StatusLayar.sukses;
    _segarkanKotakTerpilih();
  }

  // Kotak yang lagi dibuka harus ikut data terbaru. Kalau sudah terhapus -> null.
  void _segarkanKotakTerpilih() {
    final KotakKunjungan? lama = _kotakTerpilih;
    if (lama == null) return;

    KotakKunjungan? baru;
    for (final KotakKunjungan k in _daftarKotak) {
      if (k.idJadwal == lama.idJadwal) {
        baru = k;
        break;
      }
    }
    _kotakTerpilih = baru;
  }

  // Dipakai setelah aksi berhasil menyimpan. Kalau penyegaran gagal, data
  // sudah terlanjur tersimpan, jadi cukup kasih tahu lewat pesan aksi.
  Future<void> _segarkanSetelahAksi() async {
    try {
      await _ambilData();
    } catch (e) {
      debugPrint('Gagal menyegarkan daftar setelah aksi: $e');
      _pesanGalatAksi =
          'Perubahan berhasil, tetapi daftar gagal diperbarui. Muat ulang halaman.';
    }
  }

  // ---- Tambah ----

  // Tombol Simpan di form Tambah. Urutannya:
  // validasi -> simpan hewan (dapat id) -> simpan jadwal -> segarkan daftar.
  // Kalau jadwal gagal, hewan yang barusan tersimpan dibatalkan (rollback).
  Future<bool> tambah({
    required String nama,
    required int? idJenis,
    required String? jenisKelamin,
    required String usiaTeks,
    required String rasTeks,
    required String beratTeks,
    required String deskripsiTeks,
    required String jenisPerawatan,
    required DateTime? tanggal,
  }) async {
    // Cegah dobel tekan: kalau masih menyimpan, abaikan.
    if (_sedangMenyimpan) return false;

    // 1. Validasi
    final Map<BidangForm, String> galat = ValidasiPet.validasiForm(
      nama: nama,
      idJenis: idJenis,
      jenisKelamin: jenisKelamin,
      usiaTeks: usiaTeks,
      beratTeks: beratTeks,
      jenisPerawatan: jenisPerawatan,
      tanggal: tanggal,
      hariIni: _jam(),
      cekTanggalMasaLalu: true,
    );
    if (galat.isNotEmpty) {
      _galatBidang = galat;
      _hasilSimpan = HasilSimpan.belum;
      _pesanGagalSimpan = null;
      _beritahu();
      return false;
    }

    // 2. Siapkan data. Sampai sini semua kolom wajib pasti terisi,
    // jadi tanda ! di bawah aman.
    final Hewan hewan = Hewan(
      idJenis: idJenis!,
      nama: nama.trim(),
      ras: KonversiForm.teksOpsional(rasTeks),
      usiaBulan: KonversiForm.bacaUsia(usiaTeks),
      jenisKelamin: jenisKelamin!,
      berat: KonversiForm.bacaBerat(beratTeks),
      deskripsi: KonversiForm.teksOpsional(deskripsiTeks),
    );
    final DateTime tanggalBersih =
        DateTime(tanggal!.year, tanggal.month, tanggal.day); // buang jam

    _galatBidang = const <BidangForm, String>{};
    _hasilSimpan = HasilSimpan.belum;
    _pesanGagalSimpan = null;
    _sedangMenyimpan = true;
    _beritahu();

    // 3. Simpan hewan dulu supaya dapat id_hewan.
    final int idHewan;
    try {
      idHewan = await _hewanRepo.insertHewan(hewan);
    } catch (e) {
      debugPrint('Gagal menyimpan hewan: $e');
      _akhiriSimpan(berhasil: false, pesan: 'Data gagal disimpan. Coba lagi.');
      return false;
    }

    // 4. Simpan jadwal. Kalau gagal, batalkan hewan tadi.
    try {
      await _jadwalRepo.insertJadwal(JadwalPerawatan(
        idHewan: idHewan,
        jenisPerawatan: jenisPerawatan.trim(),
        tanggal: tanggalBersih,
      ));
    } catch (e) {
      debugPrint('Gagal menyimpan jadwal: $e');
      final bool bersih = await _batalkanHewan(idHewan);
      _akhiriSimpan(
        berhasil: false,
        pesan: bersih
            ? 'Data gagal disimpan. Coba lagi.'
            : 'Data gagal disimpan dan sisa data belum bisa dibersihkan. '
                'Muat ulang aplikasi.',
      );
      return false;
    }

    // 5. Berhasil: segarkan daftar lalu kabari View.
    await _segarkanSetelahAksi();
    _akhiriSimpan(berhasil: true);
    return true;
  }

  // Menghapus hewan yang sudah terlanjur tersimpan (jadwalnya ikut terhapus
  // oleh repository). Mengembalikan false kalau pembatalannya sendiri gagal.
  Future<bool> _batalkanHewan(int idHewan) async {
    try {
      await _hewanRepo.deleteHewan(idHewan);
      return true;
    } catch (e) {
      debugPrint('Rollback gagal: $e');
      return false;
    }
  }

  // Menutup proses simpan: matikan loading, isi hasil, lalu kabari View.
  void _akhiriSimpan({required bool berhasil, String? pesan}) {
    _sedangMenyimpan = false;
    _hasilSimpan = berhasil ? HasilSimpan.berhasil : HasilSimpan.gagal;
    _pesanGagalSimpan = berhasil ? null : pesan;
    _beritahu();
  }

    // ---- Pembantu untuk aksi ubah ----

  // Mengisi pesan gagal untuk aksi tanpa form (centang, hapus, edit catatan).
  void _gagalAksi(String pesan) {
    _pesanGalatAksi = pesan;
    _beritahu();
  }

  // Mengambil data TERBARU dari repository, bukan dari kotak di layar
  // (kotak bisa sudah basi). Mengembalikan null kalau datanya sudah tidak ada.
  Future<Hewan?> _cariHewan(int idHewan) async {
    final List<Hewan> semua = await _hewanRepo.getAllHewan();
    for (final Hewan h in semua) {
      if (h.idHewan == idHewan) return h;
    }
    return null;
  }

  Future<JadwalPerawatan?> _cariJadwal(int idJadwal) async {
    final List<JadwalPerawatan> semua = await _jadwalRepo.getAllJadwal();
    for (final JadwalPerawatan j in semua) {
      if (j.idJadwal == idJadwal) return j;
    }
    return null;
  }

  // Mengembalikan data hewan ke nilai lama. false kalau pengembaliannya gagal.
  Future<bool> _pulihkanHewan(Hewan lama) async {
    try {
      await _hewanRepo.updateHewan(lama);
      return true;
    } catch (e) {
      debugPrint('Pemulihan data hewan gagal: $e');
      return false;
    }
  }

  // ---- Edit spesifikasi ----

  // Tombol Simpan di form Edit. Sama seperti Tambah, bedanya:
  // tanggal masa lalu boleh, status selesai dan catatan dokter tidak berubah.
  // Urutannya: validasi -> ambil data lama -> update hewan -> update jadwal.
  // Kalau update jadwal gagal, data hewan dikembalikan ke nilai lama.
  Future<bool> editSpesifikasi(
    KotakKunjungan kotak, {
    required String nama,
    required int? idJenis,
    required String? jenisKelamin,
    required String usiaTeks,
    required String rasTeks,
    required String beratTeks,
    required String deskripsiTeks,
    required String jenisPerawatan,
    required DateTime? tanggal,
  }) async {
    if (_sedangMenyimpan) return false;

    // 1. Validasi (tanggal masa lalu tidak dicek saat Edit)
    final Map<BidangForm, String> galat = ValidasiPet.validasiForm(
      nama: nama,
      idJenis: idJenis,
      jenisKelamin: jenisKelamin,
      usiaTeks: usiaTeks,
      beratTeks: beratTeks,
      jenisPerawatan: jenisPerawatan,
      tanggal: tanggal,
      hariIni: _jam(),
      cekTanggalMasaLalu: false,
    );
    if (galat.isNotEmpty) {
      _galatBidang = galat;
      _hasilSimpan = HasilSimpan.belum;
      _pesanGagalSimpan = null;
      _beritahu();
      return false;
    }

    _galatBidang = const <BidangForm, String>{};
    _hasilSimpan = HasilSimpan.belum;
    _pesanGagalSimpan = null;
    _sedangMenyimpan = true;
    _beritahu();

    // 2. Ambil data lama: dipakai buat mempertahankan status/catatan dan buat rollback.
    final Hewan? hewanLama;
    final JadwalPerawatan? jadwalLama;
    try {
      hewanLama = await _cariHewan(kotak.idHewan);
      jadwalLama = await _cariJadwal(kotak.idJadwal);
    } catch (e) {
      debugPrint('Gagal membaca data lama: $e');
      _akhiriSimpan(
        berhasil: false,
        pesan: 'Perubahan gagal disimpan. Coba lagi.',
      );
      return false;
    }
    if (hewanLama == null || jadwalLama == null) {
      _akhiriSimpan(
        berhasil: false,
        pesan: 'Data tidak ditemukan. Muat ulang halaman.',
      );
      return false;
    }

    // 3. Susun data baru. idJenis dan jenisKelamin pasti terisi (lolos validasi).
    final Hewan hewanBaru = Hewan(
      idHewan: hewanLama.idHewan,
      idJenis: idJenis!,
      nama: nama.trim(),
      ras: KonversiForm.teksOpsional(rasTeks),
      usiaBulan: KonversiForm.bacaUsia(usiaTeks),
      jenisKelamin: jenisKelamin!,
      berat: KonversiForm.bacaBerat(beratTeks),
      deskripsi: KonversiForm.teksOpsional(deskripsiTeks),
    );
    final JadwalPerawatan jadwalBaru = JadwalPerawatan(
      idJadwal: jadwalLama.idJadwal,
      idHewan: jadwalLama.idHewan,
      jenisPerawatan: jenisPerawatan.trim(),
      tanggal: DateTime(tanggal!.year, tanggal.month, tanggal.day), // buang jam
      catatan: jadwalLama.catatan, // tidak berubah
      selesai: jadwalLama.selesai, // tidak berubah
    );

    // 4. Update hewan dulu.
    try {
      await _hewanRepo.updateHewan(hewanBaru);
    } catch (e) {
      debugPrint('Gagal mengubah hewan: $e');
      _akhiriSimpan(
        berhasil: false,
        pesan: 'Perubahan gagal disimpan. Coba lagi.',
      );
      return false;
    }

    // 5. Update jadwal. Kalau gagal, kembalikan hewan ke nilai lama.
    try {
      await _jadwalRepo.updateJadwal(jadwalBaru);
    } catch (e) {
      debugPrint('Gagal mengubah jadwal: $e');
      final bool pulih = await _pulihkanHewan(hewanLama);
      _akhiriSimpan(
        berhasil: false,
        pesan: pulih
            ? 'Perubahan gagal disimpan. Coba lagi.'
            : 'Perubahan gagal disimpan dan data hewan belum bisa '
                'dikembalikan. Muat ulang aplikasi.',
      );
      return false;
    }

    // 6. Berhasil.
    await _segarkanSetelahAksi();
    _akhiriSimpan(berhasil: true);
    return true;
  }

  // ---- Toggle selesai ----

  // Centang atau batal centang. Nilai baru = kebalikan nilai di repository
  // saat ini. Catatan dokter tidak disentuh. Tidak membuka form dan tidak
  // membuat layar berubah jadi loading.
  Future<bool> ubahSelesai(KotakKunjungan kotak) async {
    try {
      final JadwalPerawatan? lama = await _cariJadwal(kotak.idJadwal);
      if (lama == null) {
        _gagalAksi('Data tidak ditemukan. Muat ulang halaman.');
        return false;
      }
      await _jadwalRepo.updateJadwal(JadwalPerawatan(
        idJadwal: lama.idJadwal,
        idHewan: lama.idHewan,
        jenisPerawatan: lama.jenisPerawatan,
        tanggal: lama.tanggal,
        catatan: lama.catatan,
        selesai: !lama.selesai,
      ));
    } catch (e) {
      debugPrint('Gagal mengubah status selesai: $e');
      _gagalAksi('Status gagal diubah. Coba lagi.');
      return false;
    }

    await _segarkanSetelahAksi();
    _beritahu();
    return true;
  }

    // ---- Edit catatan dokter ----

  // Hanya boleh kalau kunjungan sudah selesai. Aturan ini dicek ke data
  // TERBARU di repository, bukan ke kotak di layar (kotak bisa sudah basi).
  // Catatan kosong atau spasi doang = catatan dihapus (disimpan sebagai null).
  Future<bool> editCatatan(KotakKunjungan kotak, String catatan) async {
    try {
      final JadwalPerawatan? lama = await _cariJadwal(kotak.idJadwal);
      if (lama == null) {
        _gagalAksi('Data tidak ditemukan. Muat ulang halaman.');
        return false;
      }
      if (!lama.selesai) {
        _gagalAksi('Catatan dokter hanya bisa diisi setelah kunjungan selesai.');
        return false;
      }
      await _jadwalRepo.updateJadwal(JadwalPerawatan(
        idJadwal: lama.idJadwal,
        idHewan: lama.idHewan,
        jenisPerawatan: lama.jenisPerawatan,
        tanggal: lama.tanggal,
        catatan: KonversiForm.teksOpsional(catatan),
        selesai: lama.selesai,
      ));
    } catch (e) {
      debugPrint('Gagal menyimpan catatan: $e');
      _gagalAksi('Catatan gagal disimpan. Coba lagi.');
      return false;
    }

    await _segarkanSetelahAksi();
    _beritahu();
    return true;
  }

  // ---- Hapus ----

  // Dipanggil setelah user setuju di dialog konfirmasi (dialognya urusan View).
  // Yang dihapus hewannya; jadwalnya ikut terhapus oleh repository (cascade).
  Future<bool> hapus(KotakKunjungan kotak) async {
    try {
      await _hewanRepo.deleteHewan(kotak.idHewan);
    } catch (e) {
      debugPrint('Gagal menghapus: $e');
      _gagalAksi('Data gagal dihapus. Coba lagi.');
      return false;
    }

    await _segarkanSetelahAksi();
    _beritahu();
    return true;
  }

  // ---- Pendukung ----

  // Dipanggil saat kotak di-tap.
  void pilihKotak(KotakKunjungan kotak) {
    _kotakTerpilih = kotak;
    _beritahu();
  }

  // Dipanggil tiap form dibuka: buang error dan hasil simpan sebelumnya.
  void bukaForm() {
    _galatBidang = const <BidangForm, String>{};
    _hasilSimpan = HasilSimpan.belum;
    _pesanGagalSimpan = null;
    _beritahu();
  }

  // Dipanggil setelah snackbar tampil, supaya nggak muncul dua kali.
  void bersihkanPesanAksi() {
    if (_pesanGalatAksi == null) return;
    _pesanGalatAksi = null;
    _beritahu();
  }
}