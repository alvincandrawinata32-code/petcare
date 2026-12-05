# petcare

## Struktur Database (PDM)

Database lokal memakai SQLite (sqflite) dengan **3 tabel** dan **2 relasi one-to-many**.

### Tabel `jenis_hewan`

Tabel master (data awal / seed).

| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| `id_jenis` | INTEGER | PK | Autoincrement |
| `nama_jenis` | TEXT | - | NOT NULL, UNIQUE |

### Tabel `hewan`

Entitas utama (CRUD).

| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| `id_hewan` | INTEGER | PK | Autoincrement |
| `id_jenis` | INTEGER | FK | NOT NULL, mengacu ke `jenis_hewan.id_jenis` |
| `nama` | TEXT | - | NOT NULL |
| `ras` | TEXT | - | Boleh kosong |
| `tanggal_lahir` | TEXT | - | NOT NULL, format `YYYY-MM-DD` |
| `jenis_kelamin` | TEXT | - | Jantan / Betina |
| `berat` | REAL | - | Dalam kg, boleh kosong |
| `catatan` | TEXT | - | Boleh kosong |

### Tabel `jadwal_perawatan`

Jadwal vaksinasi dan pemeriksaan.

| Kolom | Tipe | Kunci | Keterangan |
|---|---|---|---|
| `id_jadwal` | INTEGER | PK | Autoincrement |
| `id_hewan` | INTEGER | FK | ON DELETE CASCADE, mengacu ke `hewan.id_hewan` |
| `jenis_perawatan` | TEXT | - | NOT NULL |
| `tanggal` | TEXT | - | NOT NULL, format `YYYY-MM-DD` |
| `catatan` | TEXT | - | Boleh kosong |
| `selesai` | INTEGER | - | 0 = belum, 1 = sudah |

### Relasi Antar Tabel

| Relasi | Kardinalitas | Keterangan |
|---|---|---|
| `jenis_hewan` memiliki `hewan` | 1 : N | Satu jenis dimiliki banyak hewan. Setiap hewan tepat satu jenis. |
| `hewan` punya `jadwal_perawatan` | 1 : N | Satu hewan bisa punya banyak jadwal atau belum punya sama sekali. Setiap jadwal tepat satu hewan. |

### Catatan Penting

- **PK** = Primary Key, **FK** = Foreign Key.
- Menghapus hewan otomatis menghapus jadwalnya (`ON DELETE CASCADE`). Diaktifkan dengan `PRAGMA foreign_keys = ON` di `onConfigure`.
- Status jadwal (Akan datang / Terlewat / Selesai) **tidak disimpan di database**, tetapi dihitung di ViewModel dari kolom `tanggal` dan `selesai`.
- Riwayat perawatan adalah `jadwal_perawatan` dengan `selesai = 1`, sehingga tidak perlu tabel tambahan.
- Tanggal disimpan sebagai `TEXT` (`YYYY-MM-DD`) dan boolean sebagai `INTEGER` 0/1, karena SQLite tidak punya tipe DATE dan BOOLEAN.


### View
- View adalah bagian yang digunakan untuk menampilkan antarmuka yang digunakan oleh pengguna untuk berkomunikasi dengan sistem.
- Pemanggilan atau penggunaan data tidak boleh langsung menuju ke bagian database, tetapi harus memanggil bagian dari ViewModel. Hal tersebut bertujuan untuk memisahkan tanggung jawab yang mencegah kebocoran memori, menjaga data tetap aman saat layar berubah, serta mempermudah dalam proses pengujian sistem.
