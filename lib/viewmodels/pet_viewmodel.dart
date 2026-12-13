import 'package:flutter/foundation.dart';

import '../data/repositories/hewan_repository.dart';
import '../data/repositories/jadwal_repository.dart';
import '../data/repositories/jenis_repository.dart';
import '../models/hewan.dart';
import '../models/jadwal_perawatan.dart';
import '../models/jenis_hewan.dart';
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
  })  : _jenisRepo = jenisRepo,
        _hewanRepo = hewanRepo,
        _jadwalRepo = jadwalRepo;

  final JenisRepository _jenisRepo;
  final HewanRepository _hewanRepo;
  final JadwalRepository _jadwalRepo;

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
      _statusLayar =
          _daftarKotak.isEmpty ? StatusLayar.kosong : StatusLayar.sukses;
    } catch (e) {
      debugPrint('Gagal memuat data: $e');
      _statusLayar = StatusLayar.galat;
      _pesanGalatMuat = 'Data gagal dimuat. Coba lagi.';
    }
    _beritahu();
  }

  // Mengambil tiga daftar dari repository lalu menyambungnya jadi kotak.
  // Tidak mengubah status layar, jadi aksi lain (tambah, hapus, dll) bisa
  // memakainya tanpa layar berkedip jadi loading. Kalau gagal, melempar error.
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