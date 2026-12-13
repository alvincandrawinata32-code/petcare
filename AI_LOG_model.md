# AI Usage Log - [Zhaara Fitrahayu] - Peran 1: Model & Data

Kelompok: 2

| No | Tanggal | Tools AI | Prompt (ringkas) | Hasil dipakai? | Perubahan yang saya lakukan & alasannya |
| 1 | 12/6/2026 | Claude | Kegunaan copyWith yang terdapat pada model hewan dan jadwal_perawatan | `Hewan copyWith({int? idHewan})` Ya dipahami & dipakai | copyWith membuat salinan objek dengan sebagian field diganti. Field yang diganti hanya idHewan, karena idHewan belum ada saat objek dibuat dari form dan baru dibuat oleh database saat data disimpan. Karena semua field bersifat final (tidak bisa diubah langsung), maka dibuat salinan objek yang sudah dipasangi idHewan. Ini dipakai di tambahHewan pada FakeRepository |
| 2 | 12/6/2026 | Claude | Menyusun kode untuk unit test pet_repository_test_1.dart | Ya, dipakai |  Test mencakup model (toMap dan fromMap), repository (tambah, ubah, hapus), cascade, seed jenis, dan simulasiError. Saya menjalankan flutter test lalu menyesuaikan nama method dengan kontrak |


## Refleksi singkat
- Bagian yang paling banyak dibantu AI:
- Kesalahan AI yang saya temukan dan perbaiki:
- Hal yang saya pelajari:
