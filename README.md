`PetCare`
Aplikasi pencatatan pemeriksaan hewan, dengan status selesai dan belum selesai serta biodata hewan peliharaan dan catatan doker 

KONTRAK TIM:

///Pembagian Peran :
- 1. Model & Data (Zhaara Fitrahayu) : Model, repository, sqflite, FakeRepository, test repository
- 2. ViewModel (Alvin Candra Winata) : State, validasi, logika bisnis, `main.dart`, test ViewModel
- 3. View (Aurora Azizah Wahyurizki) : Screen, widget, navigasi, widget test
- 4. Pencarian & Filter (Artani Muhammad Riski) : ViewModel, test ViewModel

///Fitur :
1. Tambah hewan sekaligus jadwal perawatannya dalam satu form (satu hewan = satu kunjungan).
2. Daftar kunjungan: yang belum selesai di atas, yang selesai di bawah.
3. Ubah data hewan dan jadwal, tandai selesai atau batal selesai, hapus.
4. Catatan dokter: hanya bisa diisi setelah kunjungan selesai, dan tetap tersimpan walau centang dibatalkan.
5. Dashboard ringkasan: jumlah belum selesai, jumlah selesai, dan jadwal terdekat.
6. Validasi input dengan pesan error per kolom, serta tampilan loading, error, dan data kosong.
7. Pencarian dan filter

///Struktur Database (PDM) :
Database lokal memakai SQLite (sqflite) dengan 3 tabel dan 2 relasi one-to-many.

Tabel `jenis_hewan` (data awal) :
- `id_jenis` : INTEGER (PK, autoincrement)
- `nama_jenis` : TEXT (NOT NULL, UNIQUE)
- Data awal : 1 Ayam, 2 Sapi, 3 Kambing, 4 Kucing, 5 Anjing, 6 Bebek.

Tabel `hewan` :
- `id_hewan` : INTEGER (PK, autoincrement)
- `id_jenis` : INTEGER (FK ke `jenis_hewan`, NOT NULL)
- `nama` : TEXT (NOT NULL)
- `ras` : TEXT (Boleh kosong)
- `usia_bulan` : INTEGER (NOT NULL, 1 sampai 240)
- `jenis_kelamin` : TEXT (Jantan atau Betina)
- `berat` : REAL (Dalam kg, boleh kosong)
- `deskripsi` : TEXT (Boleh kosong)

Tabel `jadwal_perawatan` :
- `id_jadwal` : INTEGER (PK, autoincrement)
- `id_hewan` : INTEGER (FK ke `hewan`, NOT NULL, ON DELETE CASCADE)
- `jenis_perawatan` : TEXT (NOT NULL)
- `tanggal` : TEXT (NOT NULL, format `YYYY-MM-DD`)
- `catatan` : TEXT (Catatan dokter, boleh kosong)
- `selesai` : INTEGER (0 = belum, 1 = selesai)

///Aturan Validasi Input :
- Nama : Wajib. Spasi saja dianggap kosong
- Jenis hewan : Wajib dipilih
- Jenis kelamin : Wajib (Jantan atau Betina)
- Usia : Wajib, bilangan bulat 1 sampai 240 (bulan)
- Berat : Opsional. Kalau diisi harus lebih dari 0 (koma atau titik boleh)
- Ras, deskripsi : Opsional
- Jenis perawatan : Wajib
- Tanggal jadwal : Wajib. Tidak boleh sebelum hari ini saat Tambah, tetapi boleh saat Edit
- Catatan dokter : Opsional, hanya bisa diubah kalau kunjungan sudah selesai

///Daftar State :
1. statusLayar : kondisi layar daftar (awal, memuat, kosong, sukses, galat)
2. pesanGalatMuat : teks error kalau gagal muat data
3. daftarKotak : daftar kotak kunjungan, sudah terurut
4. daftarJenis : isi dropdown jenis hewan
5. galatBidang : pesan error per kolom form (kunci: nama, jenis, jenisKelamin, usia, berat, jenisPerawatan, tanggal)
6. sedangMenyimpan : true/false, buat loading tombol Simpan
7. hasilSimpan : belum, berhasil, atau gagal
8. pesanGagalSimpan : alasan kalau hasilSimpan gagal
9. pesanGalatAksi : pesan gagal centang, hapus, atau edit catatan (ditampilin snackbar)
10. kotakTerpilih : kotak yang lagi dibuka di layar detail

///Daftar Method :
1. muatData() : layar awal dibuka dan tombol Coba lagi
2. tambah(...) : tombol Simpan di form Tambah, hasil true/false
3. editSpesifikasi(kotak, ...) : tombol Simpan di form Edit, hasil true/false
4. ubahSelesai(kotak) : centang atau batal centang, hasil true/false
5. editCatatan(kotak, catatan) : ubah catatan dokter, hasil true/false
6. hapus(kotak) : dipanggil setelah user setuju di dialog konfirmasi, hasil true/false
7. pilihKotak(kotak) : saat kotak di-tap
8. bukaForm() : tiap form dibuka, buat bersihin error lama
9. bersihkanPesanAksi() : setelah snackbar tampil


